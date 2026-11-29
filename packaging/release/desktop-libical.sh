#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 3 https://codeload.github.com/libical/libical/tar.gz/refs/tags/v3.0.20 -o "$work/libical.tar.gz"
if command -v sha256sum >/dev/null; then checksum=(sha256sum); else checksum=(shasum -a 256); fi
echo 'e73de92f5a6ce84c1b00306446b290a2b08cdf0a80988eca0a2c9d5c3510b4c2  libical.tar.gz' |
  (cd "$work" && "${checksum[@]}" -c)
tar -xzf "$work/libical.tar.gz" -C "$work"
cmake -S "$work/libical-3.0.20" -B "$work/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$1" \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DSTATIC_ONLY=ON -DICAL_GLIB=OFF \
  -DICAL_BUILD_DOCS=OFF -DLIBICAL_BUILD_TESTING=OFF -DWITH_CXX_BINDINGS=OFF \
  -DUSE_BUILTIN_TZDATA=ON -DCMAKE_DISABLE_FIND_PACKAGE_ICU=ON "${@:2}"
cmake --build "$work/build" --parallel 3
cmake --install "$work/build"
