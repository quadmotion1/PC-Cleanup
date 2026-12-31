# Getting signed releases

[SignPath Foundation](https://signpath.org) signs open-source projects for free. Its
[conditions](https://signpath.org/terms.html), checked on 30 December 2026:

## Ready

- [x] OSI-approved license (MIT). Blood, whose runtime is built in, is MIT too
- [x] Built from public source by GitHub-hosted machines (`.github/workflows/build.yml`)
- [x] Product name and version set in both programs, the same in each build
- [x] Setup comes with an uninstaller, and the README explains uninstalling
- [x] Asks before it deletes anything
- [x] The update check can be turned off, and the README says what it sends
- [x] Privacy statement and "Code signing policy" section in the README

## To do before applying

- [ ] Publish the repository, and check that the Build workflow passes there
- [ ] Publish a first release. It has to be out, unsigned, in the form that will be signed
- [ ] Turn on two-factor sign-in for GitHub, and later for SignPath
- [ ] Have some visible use of the project. SignPath asks for a "verifiable reputation" without giving a number
- [ ] Apply at <https://signpath.org/apply>

## After approval

- [ ] Add this to "Code signing policy" in the README and to each release page:
      Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by
      [SignPath Foundation](https://signpath.org)
- [ ] Add signing to the workflow. It takes two rounds, because Setup contains the app: sign
      `PC Cleanup.exe`, build Setup around the signed copy, then sign Setup
- [ ] Approve every release by hand in SignPath
- [ ] Publish a release only after its Setup is signed: the updater offers whatever is published

Windows will show **SignPath Foundation** as the publisher. SignPath can refuse a project, or withdraw a
certificate if the conditions are broken.
