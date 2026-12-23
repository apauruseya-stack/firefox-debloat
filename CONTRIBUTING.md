# Contributing

Thanks for your interest. This is a personal toolkit shared as-is, but PRs are welcome.

## Ground rules

- **No em dashes or en dashes** in documentation. Use regular hyphens (`-`).
- Keep changes reversible and consistent with the existing layer model (policies -> debloat block -> Arkenfox -> Betterfox -> overrides).
- Don't commit real profile data, backups, `prefs.js`, `user-overrides.js` or anything under `.gitignore`.
- Keep the AGPL-3.0 license intact for vendored firefox-debloat code.

## How to contribute

1. Fork and create a feature branch.
2. Make your change. If you touch scripts, run the linters:
   - Windows: `Invoke-ScriptAnalyzer -Path windows\firefox-debloat.ps1`
   - Linux: `shellcheck linux/*.sh tests/*.sh scripts/*.sh`
3. Update the README if behavior changes. Run `tests/check-readme.sh` (Linux) to keep config documented.
4. Open a PR with a clear description and, if applicable, screenshots.

## Releasing

1. Make sure `main` is green.
2. Build the asset hash for the commit you are about to tag. `install/` is not part of the asset, so the hash does not depend on the pin you are about to change:
   ```bash
   git archive --format=zip --prefix=firefox-debloat/ -o /tmp/firefox-debloat-vX.Y.Z.zip HEAD -- \
     .gitattributes .gitignore config linux overrides screenshots scripts windows \
     README.md LICENSE CONTRIBUTING.md SECURITY.md
   sha256sum /tmp/firefox-debloat-vX.Y.Z.zip
   ```
3. In `install/install.ps1`, set `$DefaultVersion`, and add the version to `$Releases` (with that hash) and to `$Assets` (`firefox-debloat-vX.Y.Z.zip`).
4. Update `CHANGELOG.md`, commit, then tag and push: `git tag vX.Y.Z` and `git push origin vX.Y.Z`.
5. The Release workflow (`.github/workflows/release.yml`) runs the tests, builds the asset, checks the pin, and publishes the release.

## Areas that need help

- Scripting the Linux merge step further (already added; improvements welcome).
- macOS support (policies path and profile locations).
- More override recipes.
- Translations.

## Code of conduct

Be kind. This project exists to help people take control of their browser. Disagreements about privacy trade-offs are fine; personal attacks are not.