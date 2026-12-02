# AppImage and portable Linux

Choose x86-64 or ARM64 from [GitHub Releases](https://github.com/YoungLionOrganization/Calendar/releases/latest).

```sh
chmod +x younglion-calendar-0.2.2-linux-x86_64.AppImage
./younglion-calendar-0.2.2-linux-x86_64.AppImage
```

If the system has no FUSE support, run the same file with `--appimage-extract-and-run`. You can also extract the portable archive and run `YoungLionCalendar.AppDir/AppRun`. The AppImage and portable archive require a glibc-based distribution. Alpine and NuraOS have their own APK.

The release build verifies that the type-2 AppImage contains an ELF runtime for the stated architecture before artifact upload.
