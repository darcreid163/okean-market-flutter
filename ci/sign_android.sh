#!/usr/bin/env bash
# Usage: bash ci/sign_android.sh input.apk signed.apk /private/market.p12
# Run only on a trusted signing host. apksigner prompts for the keystore password.
set -euo pipefail
umask 077
test "$#" -eq 3
test -f "$1" && test -f "$3" || exit 1
test ! -e "$2" || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
apksigner verify "$1"
apksigner sign --ks "$3" --ks-key-alias okean-android --v4-signing-enabled false --out "$tmp/market.apk" "$1"
apksigner verify --verbose --print-certs "$tmp/market.apk" > "$tmp/cert"
grep -Fi 'certificate SHA-256 digest: b0be5d4c178c74a5888bf97ae244a2ce9319b0e82e1ff068a25881b4d266d279' "$tmp/cert"
grep -F 'Number of signers: 1' "$tmp/cert"
mv "$tmp/market.apk" "$2"
sha256sum "$2"
