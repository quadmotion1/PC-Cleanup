# PC Cleanup

See what is filling your drives on Windows, and choose what goes: old caches, forgotten downloads,
duplicates and very large files.

![PC Cleanup showing a map of folders beside a list of things to remove](docs/screenshot.png)

## Install

Download `PC-Cleanup-Setup.exe` from this project's Releases page and run it. It needs 64-bit Windows 10
or 11 and nothing else. It installs for your account only, so there is no administrator prompt. The app
tells you when a newer version is out (see [Updates](#updates)).

Releases are **not signed yet**, so Windows may warn about them, and Smart App Control may block them. Each
release lists a SHA-256 checksum you can compare with your download.

**To uninstall**, go to Settings > Apps > Installed apps > PC Cleanup > Uninstall. Your own files are not touched.

## Use

Tick the drives to check, press **Scan my PC**, tick what you want gone, then press **Delete permanently** or
**Move to Recycle Bin**.

- Scanning never deletes anything, and nothing starts ticked. Both buttons ask first.
- **Delete permanently** frees the space at once and cannot be undone.
- **Move to Recycle Bin** lets you change your mind. The space comes back once you empty the bin.
- Click a folder in the map to open it, or a striped tile to tick it (green stripes: safe, orange: review first).
- The arrow on a line shows the file in Explorer.
- The keyboard works too: Tab, Space, arrows, Backspace.

## Settings

Press **Settings** at the top right.

- **Theme**: System (follows Windows), Light, Dark or Midnight
- **Check for updates**: on unless you turn it off
- **Update automatically**: off unless you turn it on
- **Large files**: list them from 500 MB, 1 GB or 5 GB
- **Old downloads**: list them after 30, 90 or 180 days

## Updates

When the app starts, it asks GitHub for this project's latest release. If that is newer, a bar offers
**Update now** or **Later**. With **Update automatically** on, the app downloads the new version and
installs it when you close it.

Before a downloaded Setup runs, its SHA-256 must match the one GitHub lists for the release. This catches
a damaged or swapped download. It does not replace a signature.

## What it lists

| Type | Rule |
|---|---|
| Cache | Known cache folders of 50 MB or more. The folder is emptied, not removed |
| Project cache | Unreal `Intermediate`/`DerivedDataCache`, Unity `Library`, `node_modules` beside a `package.json` |
| Duplicate | (within the chosen drives) Files of 50 MB or more that match another file byte for byte. The copy that stays is named |
| Old download | Files of 50 MB or more in Downloads, unchanged for 30 days (or 90 or 180, see Settings) |
| Large file | Other files of 1 GB or more (or 500 MB or 5 GB, see Settings). It may be your only copy, so check first |

Close browsers, Discord, CapCut, Unreal and After Effects before clearing their caches.

## What it never lists

Windows, Program Files, AppData (except the known caches), Steam, Xbox and other game library folders,
any folder that holds an `.exe` or `.dll` (except Downloads, Desktop and similar), the rest of a Unity
or Unreal project, links, and files that exist only in the cloud.

Just before removing a file, the app checks that it hasn't changed since the scan. For a duplicate it
compares both copies again.

## Building

Needs Blood 0.0.28, LLVM/Clang, the MSVC C++ build tools and the Windows SDK. Builds both programs:

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

- `main.blood`: the message loop, input and jobs
- `ui.blood`: what the window shows
- `draw.blood`: drawing helpers and the treemap
- `scan.blood`: the rules and the scan (thresholds are at the top)
- `setup.blood`: the setup wizard and uninstaller. Setup is the same program with the app bundled inside
- `settings.blood`: the settings and their tab
- `update.blood`: finding, checking and installing new versions. The only code that uses the network
- `recycle.blood`: the only code that removes your files
- `icon.ico`: the app icon
- `win.blood`: Windows API declarations
- `scan_tests.blood`, `recycle_tests.blood`: tests
- `docs/signing.md`: what is left to do to get signed releases

To release, set the same version in `package.blood` and `setup.blood`, then push a tag such as `v1.0.0`.
GitHub builds it and prepares a draft release to check and publish. The app sees a release only once it is
**published**, is not marked as a pre-release, has a tag like `v1.2.3`, and holds `PC-Cleanup-Setup.exe`.

`"PC Cleanup.exe" --folder D:\Some\Folder` limits the scan to one folder.
`"PC Cleanup.exe" --report list.tsv` writes the list to a file without opening a window.
Add `--drives CD` to scan only `C:` and `D:`.

## Privacy

This program will not transfer any information to other networked systems unless specifically requested by
the user or the person installing or operating it.

The one connection it makes is to GitHub, to look for a new version when it starts and to download it. You
can turn that off in Settings. The request holds the app's name and version. GitHub also sees your IP
address, as with any download. Nothing about your files or your PC is sent.

## Code signing policy

Releases are not signed yet. Once they are, only files built by GitHub from this repository will be signed,
and a maintainer will approve each release by hand.

- Committers, reviewers and approvers: the owner of this repository
- Changes from anyone else are reviewed by a committer before they are merged

## License

[MIT](LICENSE)
