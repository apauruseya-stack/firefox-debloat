# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Older releases are described on the [GitHub releases](https://github.com/apauruseya-stack/firefox-debloat/releases) page.

## [Unreleased]

### Added

- Release automation (`.github/workflows/release.yml`): on a version tag it runs the tests, builds the asset, checks that `install/install.ps1` pins that version and checksum, and publishes the release.
- Issue templates, a Discussions link, and this changelog.

### Fixed

- The installer removes its temporary folder after a successful run, keeps it on failure, and no longer closes the PowerShell session on the download-only path.

## [1.2.0] - 2026-12-23

### Added

- `Convenience` section in `config/user.js`, included by the default presets: cookies, history, form data and the previous session survive a restart; the cache is still cleared.
- `sections_exclude` in `config/presets.json`; the `strict` preset excludes `Convenience`, so it still wipes data on close.
- Section exclusion in the Windows and Linux scripts.

### Changed

- The default presets keep you signed in and restore your tabs; `strict` is the clean-profile option.
- README restructured: static header, links to CONTRIBUTING and SECURITY, installer options, upstream reference.

### Removed

- Privacy Badger from the force-installed extensions; uBlock Origin already covers tracker blocking.

### Fixed

- The merge script in the v1.1.1 release could not parse (`param()` after variable assignments). The one-liner now ships the repaired script.
- The revert fixture in the smoke tests used a pref the managed block sets, which made the `prefs.js restored` check fail.
- The weekly upstream check opened duplicate issues. It now compares the SHA-256 of the upstream `user.js`, keeps a single issue, and closes it when the pins are current.

[Unreleased]: https://github.com/apauruseya-stack/firefox-debloat/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/apauruseya-stack/firefox-debloat/releases/tag/v1.2.0
