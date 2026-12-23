#!/usr/bin/env bash
# One-line installer for firefox-debloat (Linux).
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/apauruseya-stack/firefox-debloat/main/install/install.sh | bash
#
#   # With options for linux/firefox-debloat.sh:
#   curl -fsSL .../install.sh | bash -s -- --preset strict
#
#   # Download and verify only, do not run anything:
#   curl -fsSL .../install.sh | FIREFOX_DEBLOAT_NO_LAUNCH=1 bash
#
#   # A specific version:
#   curl -fsSL .../install.sh | FIREFOX_DEBLOAT_VERSION=v1.1.1 bash
#
# Downloads a pinned release, verifies its SHA-256 checksum, unpacks it to a
# temporary folder, runs the Linux script and the Arkenfox/Betterfox merge,
# then removes the folder. The folder is kept if something fails, or when
# FIREFOX_DEBLOAT_NO_LAUNCH is set, so it can be inspected.
#
# Requires bash 4+ (associative arrays), curl, sha256sum and unzip.
set -euo pipefail

OWNER='apauruseya-stack'
REPO='firefox-debloat'
DEFAULT_VERSION='v1.2.0'

# Pinned releases and their SHA-256 checksums. Keep in sync with install.ps1.
declare -A SHA256=(
  [v1.1.0]='8be484db3cc3251f2cdd121afe41303633a4ee9b6b50988d1f15a606beb6095b'
  [v1.1.1]='aec0cbfe89dcb7c94e8d4259489fc12ac7a564968c76566ec324996247d2ac5b'
  [v1.2.0]='3a9be23094f479b0e0bd86db65c7309e9573c5c1959749e60991f7144e50138b'
)
# Release asset names changed once during the rename from firefox-hardened.
declare -A ASSET=(
  [v1.1.0]='firefox-hardened-v1.1.0.zip'
  [v1.1.1]='firefox-debloat-v1.1.1.zip'
  [v1.2.0]='firefox-debloat-v1.2.0.zip'
)

temp=''
keep=0
cleanup() {
  if [ -n "$temp" ] && [ -d "$temp" ]; then
    if [ "$keep" = 1 ]; then
      printf '\nTemporary folder kept: %s\n' "$temp"
    else
      rm -rf "$temp"
    fi
  fi
}
trap cleanup EXIT

info() { printf '\033[32m==> %s\033[0m\n' "$*"; }
die() {
  printf '\033[31mxx %s\033[0m\n' "$*" >&2
  keep=1
  exit 1
}

for tool in curl sha256sum unzip; do
  command -v "$tool" >/dev/null 2>&1 || die "Missing '$tool'. Install it first (for example: sudo apt install curl unzip)."
done

version="${FIREFOX_DEBLOAT_VERSION:-$DEFAULT_VERSION}"
if [ -z "${SHA256[$version]:-}" ]; then
  die "Unknown version '$version'. Known: ${!SHA256[*]}"
fi
expected="${SHA256[$version]}"
asset="${ASSET[$version]:-firefox-debloat-$version.zip}"
url="https://github.com/$OWNER/$REPO/releases/download/$version/$asset"

temp=$(mktemp -d)

info "Downloading $version..."
curl -fsSL -o "$temp/$asset" "$url" || die "Download failed: $url"

info "Verifying the SHA-256 checksum..."
actual=$(sha256sum "$temp/$asset" | cut -d' ' -f1)
if [ "$actual" != "${expected,,}" ]; then
  die "Checksum mismatch. Expected $expected but got $actual. Nothing was run."
fi
printf '   checksum OK\n'

unzip -q "$temp/$asset" -d "$temp/app"
root=
for dir in "$temp"/app/*/; do
  root=${dir%/}
  break
done
if [ -z "$root" ] || [ ! -d "$root" ]; then
  die "Unexpected archive layout in $temp/app."
fi

if [ "${FIREFOX_DEBLOAT_NO_LAUNCH:-}" = '1' ]; then
  keep=1
  info "Downloaded and verified. The files are in: $root"
  exit 0
fi

info "Running linux/firefox-debloat.sh..."
bash "$root/linux/firefox-debloat.sh" "$@"

if [ -f "$root/scripts/merge-arkenfox-betterfox.sh" ]; then
  info "Running scripts/merge-arkenfox-betterfox.sh (Arkenfox + Betterfox layer)..."
  bash "$root/scripts/merge-arkenfox-betterfox.sh"
fi

info "Done."
