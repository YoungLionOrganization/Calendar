#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
prefix="younglion-calendar-$1"
directory=$2

expected() {
  printf '%s\n' "$prefix.tar.gz" "$prefix-arch-x86_64.pkg.tar.zst"
  for arch in x86_64 aarch64; do
    printf '%s\n' "$prefix-debian-13-$arch.deb" "$prefix-ubuntu-26.04-$arch.deb" \\
      "$prefix-fedora-44-$arch.rpm" "$prefix-alpine-3.23-$arch.apk" "$prefix-alpine-3.23-$arch.rsa.pub" \\
      "$prefix-linux-$arch.flatpak" "$prefix-linux-$arch.AppImage" "$prefix-linux-$arch-portable.tar.gz"
  done
  for arch in x86_64 arm64; do
    printf '%s\n' "$prefix-windows-$arch.zip" "$prefix-windows-$arch-setup.exe"
  done
  for arch in x86_64 arm64 universal; do
    printf '%s\n' "$prefix-macos-$arch.zip" "$prefix-macos-$arch.dmg"
  done
  for abi in arm64-v8a armeabi-v7a x86_64 x86 universal; do
    printf '%s\n' "$prefix-android-$abi.apk"
  done
  printf '%s\n' "$prefix-android-universal.aab"
}
diff -u <(expected | LC_ALL=C sort) <(
  find "$directory" -mindepth 1 -maxdepth 1 ! -name SHA256SUMS ! -name candidate.json -printf '%f\n' | LC_ALL=C sort
)
while IFS= read -r name; do test -f "$directory/$name" && test -s "$directory/$name" || exit 1; done < <(expected)
