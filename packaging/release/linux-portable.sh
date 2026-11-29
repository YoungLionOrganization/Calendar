#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

tools="$RUNNER_TEMP/calendar-linux-tools"
mkdir -p "$tools" dist
for spec in linuxdeploy/linuxdeploy linuxdeploy/linuxdeploy-plugin-qt AppImage/appimagetool; do
  tool=${spec#*/}
  curl -fsSL --retry 3 "https://github.com/$spec/releases/download/continuous/$tool-$ARCH.AppImage" -o "$tools/$tool"
  chmod +x "$tools/$tool"
done
export PATH="$tools:$QT_ROOT_DIR/bin:$PATH"
export LINUXDEPLOY_PLUGIN_QT="$tools/linuxdeploy-plugin-qt"
export APPIMAGE_EXTRACT_AND_RUN=1 QML_SOURCES_PATHS="$PWD/CalendarContent:$PWD/Calendar" QMAKE="$QT_ROOT_DIR/bin/qmake"
export QML_MODULES_PATHS="$PWD"

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build --parallel 2
ctest --test-dir build --output-on-failure
# Calendar uses SQLite. Leave the other Qt SQL drivers available to CMake, then
# move them away before deployment to avoid bundling separate client libraries.
find "$QT_ROOT_DIR/plugins/sqldrivers" -maxdepth 1 -type f -name '*.so' ! -name libqsqlite.so \
  -exec mv -t "$tools" {} +
export DESTDIR="$PWD/YoungLionCalendar.AppDir"
cmake --install build
cp COPYING "$DESTDIR/"
desktop="$DESTDIR/usr/share/applications/xyz.younglion.Calendar.desktop"
icon="$DESTDIR/usr/share/icons/hicolor/scalable/apps/xyz.younglion.Calendar.svg"
linuxdeploy --appdir "$DESTDIR" --executable "$DESTDIR/usr/bin/CalendarApp" \
  --desktop-file "$desktop" --icon-file "$icon" --plugin qt
asset="dist/younglion-calendar-$VERSION-linux-$ARCH"
tar -czf "$asset-portable.tar.gz" YoungLionCalendar.AppDir
ARCH="$ARCH" appimagetool "$DESTDIR" "$asset.AppImage"
chmod +x "$asset.AppImage"
env -u LD_LIBRARY_PATH -u QT_PLUGIN_PATH -u QML2_IMPORT_PATH -u QML_IMPORT_PATH \
  QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=software xvfb-run -a timeout 45 "$asset.AppImage" --smoke-test
