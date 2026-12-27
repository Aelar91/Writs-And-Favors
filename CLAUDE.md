# Writs and Favors: release repository

Do not edit anything here. Every file in this repository is written by `tools/release-repo.js` in the addon's source
repository (github.com/Aelar91/Writs-And-Favors-Source, checked out beside this one at
`D:\projects\Writs-And-Favors-Source`), from the commented source there. The Lua here has its comments stripped, and
Data.lua and DataAlliance.lua are generated from the site's data.

To change the addon, even a one-line fix:

1. Work in the source repository. Its README.md lists the tests; these end-to-end tests are `test/e2e`
   there (`luajit test/e2e/run.lua`).
2. Bump `## Version` in `addon/WritsAndFavors/WritsAndFavors.toc` and add the version to `release/CHANGELOG.md`.
3. `node tools/release-repo.js` builds and writes this repository. It refuses to run if a file here was changed by
   hand since the last release.
4. Commit in the source repository. Then here: commit, `git tag <version>` (no "v"), and push main and the tag. The
   tag is what packages the addon and uploads it to CurseForge (`.github/workflows/release.yml`).
