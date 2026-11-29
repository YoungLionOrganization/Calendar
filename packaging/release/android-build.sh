#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

export ANDROID_NDK_ROOT="$ANDROID_SDK_ROOT/ndk/$NDK_VERSION"
export CALENDAR_ANDROID_ICAL_ROOT="$RUNNER_TEMP/android-libical"
qt_base="$RUNNER_TEMP/Qt"
args=()
case "$ABI" in
  universal)
    abis=(arm64-v8a armeabi-v7a x86_64 x86)
    args+=(-DQT_ANDROID_BUILD_ALL_ABIS=ON '-DQT_ANDROID_ABIS=arm64-v8a;armeabi-v7a;x86_64;x86')
    ;;
  *) abis=("$ABI") ;;
esac
kits=(android_arm64_v8a android_armv7 android_x86_64 android_x86)
names=(arm64-v8a armeabi-v7a x86_64 x86)
primary_kit=
python3 -m pip install 'aqtinstall==3.3.0'
for abi in "${abis[@]}"; do
  for i in "${!names[@]}"; do
    if [[ "${names[i]}" == "$abi" ]]; then kit=${kits[i]}; break; fi
  done
  if [[ -z "$primary_kit" ]]; then primary_kit=$kit; fi
  python3 -m aqt install-qt all_os android "$QT_VERSION" "$kit" --autodesktop -O "$qt_base"
  bash packaging/release/desktop-libical.sh "$CALENDAR_ANDROID_ICAL_ROOT/$abi" \
    -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_ROOT/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$abi" -DANDROID_PLATFORM=android-28
done

bash "$qt_base/$QT_VERSION/$primary_kit/bin/qt-cmake" -S . -B build-android -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DANDROID_ABI="${abis[0]}" \
  -DQT_HOST_PATH="$qt_base/$QT_VERSION/gcc_64" "${args[@]}"
cmake --build build-android --target apk --parallel 2
apk=$(find build-android/android-build -name '*-release-unsigned.apk' -print -quit)
test -s "$apk"
mkdir -p dist
asset="dist/younglion-calendar-$VERSION-android-$ABI"
cp "$apk" "$asset.apk"
if [[ "$ABI" == universal ]]; then
  cmake --build build-android --target aab --parallel 2
  bundle=$(find build-android/android-build -name '*.aab' -print -quit)
  test -s "$bundle"
  cp "$bundle" "$asset.aab"
fi
aapt="$ANDROID_SDK_ROOT/build-tools/36.0.0/aapt"
"$aapt" dump badging "$asset.apk" > apk-info.txt
grep -F "package: name='xyz.younglion.calendar'" apk-info.txt | grep -F "versionName='$VERSION'"
for abi in "${abis[@]}"; do grep -E "^native-code:.*'$abi'" apk-info.txt; done
