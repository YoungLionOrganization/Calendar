#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
: "${ANDROID_KEYSTORE:?}" "${ANDROID_KEY_ALIAS:?}" "${ANDROID_KEYSTORE_PASSWORD:?}" "${ANDROID_KEY_PASSWORD:?}"
expected=$(tr -d '[:space:]' < packaging/android/release-cert.sha256)
cert=$(keytool -exportcert -alias "$ANDROID_KEY_ALIAS" -keystore "$ANDROID_KEYSTORE" \
  -storepass:env ANDROID_KEYSTORE_PASSWORD | sha256sum | cut -d ' ' -f 1)
test "$cert" = "$expected"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
for apk in "$1"/*-android-*.apk; do
  apksigner sign --ks "$ANDROID_KEYSTORE" --ks-key-alias "$ANDROID_KEY_ALIAS" \
    --ks-pass env:ANDROID_KEYSTORE_PASSWORD --key-pass env:ANDROID_KEY_PASSWORD \
    --v4-signing-enabled false --out "$temp/package.apk" "$apk"
  apksigner verify --print-certs "$temp/package.apk" | grep -Fx "Signer #1 certificate SHA-256 digest: $expected"
  zipalign -c -P 16 4 "$temp/package.apk"
  mv "$temp/package.apk" "$apk"
done
for bundle in "$1"/*-android-*.aab; do
  jarsigner -keystore "$ANDROID_KEYSTORE" -storepass:env ANDROID_KEYSTORE_PASSWORD \
    -keypass:env ANDROID_KEY_PASSWORD -signedjar "$temp/package.aab" "$bundle" "$ANDROID_KEY_ALIAS"
  jarsigner -verify "$temp/package.aab" | grep -Fx 'jar verified.'
  mv "$temp/package.aab" "$bundle"
done
