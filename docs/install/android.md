# Android

Choose an APK from [GitHub Releases](https://github.com/YoungLionOrganization/Calendar/releases/latest). Calendar requires Android 9 or later.

| Asset suffix | Device |
| --- | --- |
| `android-arm64-v8a.apk` | Most current Android phones and tablets |
| `android-armeabi-v7a.apk` | 32-bit ARM devices |
| `android-x86_64.apk` | 64-bit Intel or AMD Android devices and emulators |
| `android-x86.apk` | 32-bit Intel Android devices and emulators |
| `android-universal.apk` | Contains all four ABIs |
| `android-universal.aab` | Android App Bundle for store distribution |

Check your device with `adb shell getprop ro.product.cpu.abilist`. Open the APK on the device or install it over USB.

```sh
adb install -r younglion-calendar-0.2.2-android-universal.apk
```

Calendar 0.2.2 uses a different certificate from the v0.2.0 test APK. To switch, export your calendars in the old app before uninstalling it. Install the new APK and import your iCalendar file. Android requires the release signing certificate to match for future in-place updates.

In **Settings**, enable reminders and grant notification access. If your device offers exact alarms, you can allow them for precise reminders. **System calendars** connects to calendars available through Android's Calendar Provider after you grant permission.

## Build from source

Use Qt for Android with matching desktop tools, Java, the Android SDK and NDK, and libical for each ABI. The [Android build script](../../packaging/release/android-build.sh) installs the kits and builds the packages used in the release. The [release guide](../releasing.md) describes signing.
