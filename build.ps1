# Builds "PC Cleanup.exe" and "PC Cleanup Setup.exe" with Blood and LLVM.
#
# Blood compiles to LLVM code, and LLVM compiles and links that here rather than through
# `blood build`, so that the C runtime is linked in: the programs then run on any 64-bit
# Windows 10 or 11 with nothing else installed. Both programs are the same code; Setup also
# carries the app as a resource, which is how it knows to act as the installer.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$llvm = 'C:\Program Files\LLVM\bin'
# The version is set in package.blood; the copies elsewhere must agree with it.
$version = [regex]::Match((Get-Content package.blood -Raw), 'version: "(\d+\.\d+\.\d+)"').Groups[1].Value
if (-not $version) { throw 'package.blood has no version like 1.2.3' }
if (-not (Select-String -Path setup.blood -SimpleMatch "const VERSION: str = `"$version`"" -Quiet)) { throw "setup.blood must say VERSION = $version" }
if (-not (Test-Path "$llvm\clang.exe")) { throw "LLVM not found in $llvm" }
if (-not $env:BLOOD_CC) { $env:BLOOD_CC = "$llvm\clang.exe" }
$env:BLOOD_CPU = 'generic' # any 64-bit processor; the default needs AVX2
blood check;  if ($LASTEXITCODE) { exit 1 }
blood test;   if ($LASTEXITCODE) { exit 1 }

$tmp = Join-Path ([IO.Path]::GetTempPath()) "pc-cleanup-build-$PID"
[void](New-Item -ItemType Directory $tmp)
try {
    blood build cleanup.main --emit ir -o "$tmp\ir";  if ($LASTEXITCODE) { exit 1 }
    # Blood lists its own compiler settings; only the runtime choice changes.
    $line = Get-Content "$tmp\ir\MANIFEST.txt" | Where-Object { $_ -like 'cflags: *' } | Select-Object -First 1
    $flags = $line.Substring(8) -replace '-fms-runtime-lib=dll', '-fms-runtime-lib=static'
    $limit = [Math]::Max(2, [int]($env:NUMBER_OF_PROCESSORS / 2))
    $jobs = @()
    foreach ($f in Get-ChildItem "$tmp\ir\*.ll") {
        while (@($jobs | Where-Object { -not $_.HasExited }).Count -ge $limit) { Start-Sleep -Milliseconds 15 }
        $p = Start-Process $env:BLOOD_CC -ArgumentList "$flags -c `"$($f.FullName)`" -o `"$tmp\$($f.BaseName).obj`"" -PassThru -NoNewWindow -WorkingDirectory "$tmp\ir"
        [void]$p.Handle # keeps the exit code readable
        $jobs += $p
    }
    $jobs | ForEach-Object { $_.WaitForExit(); if ($_.ExitCode) { throw 'LLVM could not compile the program' } }
    $objs = Get-ChildItem "$tmp\*.obj" | ForEach-Object { '"' + $_.FullName.Replace('\', '/') + '"' }
    [IO.File]::WriteAllLines("$tmp\objects.rsp", [string[]]$objs)

    function Join-Program($out, $what, $extra) {
        $here = $PSScriptRoot.Replace('\', '/')
        $rc = @"
1 ICON "$here/icon.ico"
1 24 "$here/app.manifest"
$extra
1 VERSIONINFO
FILEVERSION $($version.Replace('.', ',')),0
PRODUCTVERSION $($version.Replace('.', ',')),0
FILEOS 0x40004
FILETYPE 1
{
  BLOCK "StringFileInfo" { BLOCK "040904b0" {
    VALUE "FileDescription", "$what"
    VALUE "ProductName", "PC Cleanup"
    VALUE "FileVersion", "$version"
    VALUE "ProductVersion", "$version"
    VALUE "OriginalFilename", "$out"
  } }
  BLOCK "VarFileInfo" { VALUE "Translation", 0x409, 1200 }
}
"@
        [IO.File]::WriteAllText("$tmp\r.rc", $rc)
        & "$llvm\llvm-rc.exe" /FO "$tmp\r.res" "$tmp\r.rc";  if ($LASTEXITCODE) { throw 'llvm-rc failed' }
        & $env:BLOOD_CC -fuse-ld=lld -fms-runtime-lib=static --target=x86_64-pc-windows-msvc -o $out "@$tmp\objects.rsp" "$tmp\r.res" `
            '-Wl,/NODEFAULTLIB:msvcrt.lib' '-Wl,/SUBSYSTEM:WINDOWS' '-Wl,/ENTRY:mainCRTStartup' '-Wl,/STACK:8388608' '-Wl,/OPT:REF' '-Wl,/OPT:SAFEICF' '-Wl,/DEBUG:NONE' '-Wl,/MANIFEST:NO' '-Wl,/Brepro' `
            -lkernel32 -lsynchronization -lbcrypt -lws2_32 -llegacy_stdio_definitions -luser32 -lgdi32 -lgdiplus -lshell32 -lole32 -ladvapi32 -lwininet -ldwmapi
        if ($LASTEXITCODE) { throw "Could not write $out. If it is open, close it first." }
        Write-Output "Built $PSScriptRoot\$out"
    }
    Join-Program 'PC Cleanup.exe' 'PC Cleanup' ''
    Join-Program 'PC Cleanup Setup.exe' 'PC Cleanup Setup' "10 RCDATA `"$($PSScriptRoot.Replace('\', '/'))/PC Cleanup.exe`""
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -Confirm:$false
}
