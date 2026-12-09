# Writs and Favors: release repository

Do not edit anything here. Every file in this repository is written by `packages/writs-addon/tools/release-repo.js`
in the Raid Tools repository (`Documents/Projects/Raid Tools`), from the commented source in `packages/writs-addon`.
The Lua here has its comments stripped, and Data.lua and DataAlliance.lua are generated from the site's data.

To change the addon, even a one-line fix:

1. Work in `Raid Tools/packages/writs-addon`. Its README.md lists the tests; these end-to-end tests are `test/e2e`
   there (`luajit test/e2e/run.lua`).
2. Bump `## Version` in `addon/WritsAndFavors/WritsAndFavors.toc` and add the version to `release/CHANGELOG.md`.
3. `node tools/release-repo.js` builds and writes this repository. It refuses to run if a file here was changed by
   hand since the last release.
4. Commit in Raid Tools. Then here: commit, `git tag <version>` (no "v"), and push main and the tag. The tag is what
   packages the addon and uploads it to CurseForge (`.github/workflows/release.yml`).
