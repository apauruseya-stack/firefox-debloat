---
title: Hardening Firefox without forking
---

# Hardening Firefox without forking

Privacy forks of Firefox (LibreWolf, Mullvad Browser) trade upstream speed for better
defaults: every security fix from Mozilla has to be re-shipped by someone else.
firefox-debloat takes the other road. It keeps the official Firefox binary and stacks
configuration on top of it, so updates arrive on time and every change stays reversible.

## Three layers, one owner each

**Policies.** Firefox already has a supported configuration channel for organizations:
`policies.json` in the install directory, plus the Windows registry equivalent. It is the
only way to reach things `about:config` cannot: telemetry and crash reporting categories,
the password manager, sponsored content, Firefox Suggest, AI features, forced extensions,
the default search engine. Because it is an official feature it survives updates, and
`about:policies` shows exactly what is active. This project ships presets (quick,
recommended, strict, keep-sync) that select which policies to write, and labels each one
by risk.

**user.js, with a managed block.** Prefs that policies do not cover live in a profile's
`user.js`, read at startup. The naive approach overwrites the file. Instead the project
owns a delimited block inside it: the block is updated in place, everything around it is
left untouched, and it can be removed without a trace.

**The community layers, pinned.** Arkenfox and Betterfox are the best maintained pref
sets in the ecosystem. They are merged under a pinned commit and a SHA-256 checksum, and
the debloat block is re-applied last so its values win. When upstream moves, nothing
changes until the pin is deliberately updated.

## The ledger is the point

Every write records what was there before: file paths, byte-for-byte backups and per-pref
old and new values. That turns a pile of prefs into something you can undo. `-Revert`
restores the originals, `-Preview` shows the diff without elevation, and `-Verify`
recomputes it, so drift (a pref changed by hand, an extension removed) is detected instead
of assumed.

Presets select the layers. `quick` keeps it light, `recommended` applies everything,
`strict` locks the policies and blocks translations, `keep-sync` leaves Sync working.

## What it costs

You own the breakage. A hardened browser breaks sites, and the ledger helps you find
which pref did it, but it is still on you. Anti-fingerprinting prefs slow page loads, and
some extensions overlap. For most people `recommended` plus fixing whatever breaks is the
right answer.

## Lessons from building it

- Order matters: the debloat block must be last, or Betterfox silently overrides it.
- Firefox renames prefs between releases (`privacy.clearOnShutdown_v2` replaced the old
  `privacy.clearOnShutdown` family), so a config is a snapshot with an expiry date.
- Test against fake profiles. Redirecting APPDATA and LOCALAPPDATA to a temp folder makes
  the dangerous path safe to exercise, and Windows smoke tests behave differently on a
  machine that actually has Firefox installed.
- Idempotence is a feature: running the script twice must produce the same bytes, and the
  tests check them.
