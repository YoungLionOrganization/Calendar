# Debian and Ubuntu

Download the matching DEB from [GitHub Releases](https://github.com/YoungLionOrganization/Calendar/releases/latest). Packages are available for Debian 13 and Ubuntu 26.04 on x86-64 and ARM64.

```sh
sudo apt install ./younglion-calendar-0.2.2-debian-13-x86_64.deb
```

For another distribution version, use the [AppImage or Flatpak](../README.md) if it meets your runtime requirements, or build from source using the recipe below.

## Build from source

Use Debian 13, Ubuntu 26.04, or another release with Qt 6.8 or newer. From a checkout of this repository, download the matching versioned source tarball and use the current package recipe.

```sh
sudo apt update
sudo apt install build-essential debhelper cmake ninja-build qt6-base-dev qt6-declarative-dev libical-dev libqt6sql6-sqlite
tar -xf younglion-calendar-0.2.2.tar.gz
cp -a packaging/deb/debian younglion-calendar-0.2.2/
cd younglion-calendar-0.2.2
dpkg-buildpackage -us -uc -b
sudo apt install ../younglion-calendar_*.deb
```

Run the commands in a directory containing only the matching Calendar source and package files. APT installs the runtime QML modules and Qt SQLite plugin declared by the package. Open **YoungLion Calendar** from the application menu. Remove it with `sudo apt remove younglion-calendar`.
