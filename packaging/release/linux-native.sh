#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

archive=/work/younglion-calendar-$VERSION.tar.gz
asset=/work/dist/younglion-calendar-$VERSION-$TARGET
export CMAKE_BUILD_PARALLEL_LEVEL=2 DEBIAN_FRONTEND=noninteractive
mkdir -p /work/dist
cd /work

case "$DISTRO" in
  debian|ubuntu)
    apt-get update
    apt-get install -y --no-install-recommends build-essential debhelper cmake ninja-build \
      qt6-base-dev qt6-declarative-dev qt6-declarative-dev-tools libical-dev libqt6sql6-sqlite tzdata
    tar -xf "$archive"
    cp -a /src/packaging/deb/debian "younglion-calendar-$VERSION/"
    (cd "younglion-calendar-$VERSION" && dpkg-buildpackage -us -uc -b -j2)
    cp "younglion-calendar_${VERSION}_$(dpkg --print-architecture).deb" "$asset.deb"
    apt-get install -y --no-install-recommends "$asset.deb"
    ;;
  fedora)
    dnf install -y rpm-build cmake-rpm-macros gcc-c++ cmake ninja-build \
      qt6-qtbase-devel qt6-qtdeclarative-devel libical-devel libical-glib qt6-qtsvg tzdata
    mkdir -p rpm/SOURCES
    cp "$archive" rpm/SOURCES/
    rpmbuild -bb --define "_topdir /work/rpm" /src/packaging/fedora/younglion-calendar.spec
    cp rpm/RPMS/*/younglion-calendar-"$VERSION"-*.rpm "$asset.rpm"
    dnf install -y "$asset.rpm"
    ;;
  arch)
    pacman -Syu --noconfirm cmake ninja qt6-base qt6-declarative qt6-svg libical
    useradd -m builder
    cp /src/packaging/arch/PKGBUILD .
    chown -R builder:builder /work
    runuser -u builder -- env CMAKE_BUILD_PARALLEL_LEVEL=2 makepkg --noconfirm --noprogressbar
    cp younglion-calendar-"$VERSION"-*-x86_64.pkg.tar.zst "$asset.pkg.tar.zst"
    pacman -U --noconfirm "$asset.pkg.tar.zst"
    ;;
  alpine)
    apk add --no-cache alpine-sdk cmake ninja qt6-qtbase-dev qt6-qtdeclarative-dev \
      qt6-qtbase-sqlite qt6-qtdeclarative qt6-qtsvg libical-dev tzdata
    case "$TARGET" in
      alpine-3.23-aarch64) wayland=qt6-qtbase-x11 ;;
      alpine-3.23-x86_64) wayland=qt6-qtbase-x11 ;;
      *) exit 2 ;;
    esac
    apk add "$wayland"
    cp /src/packaging/alpine/APKBUILD .
    printf '\ndepends="$depends %s"\n' "$wayland" >> APKBUILD
    adduser -D builder
    addgroup builder abuild
    key=younglion-calendar-$VERSION-$TARGET.rsa
    su builder -c "mkdir -p ~/.abuild && openssl genrsa -out ~/.abuild/$key 3072 && openssl rsa -in ~/.abuild/$key -pubout -out ~/.abuild/$key.pub && printf 'PACKAGER_PRIVKEY=%s/.abuild/%s\n' \"\$HOME\" '$key' > ~/.abuild/abuild.conf"
    cp "/home/builder/.abuild/$key.pub" /etc/apk/keys/
    chown -R builder:builder /work
    su builder -c 'cd /work && abuild checksum && CMAKE_BUILD_PARALLEL_LEVEL=2 abuild'
    package=$(find /home/builder/packages -type f -name "younglion-calendar-$VERSION-*.apk" -print -quit)
    test -s "$package"
    cp "$package" "$asset.apk"
    cp "/home/builder/.abuild/$key.pub" /work/dist/
    apk add "$asset.apk"
    ;;
  *) exit 2 ;;
esac

test -f /usr/share/applications/xyz.younglion.Calendar.desktop
test -f /usr/share/icons/hicolor/scalable/apps/xyz.younglion.Calendar.svg
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software timeout 30 CalendarApp --smoke-test
