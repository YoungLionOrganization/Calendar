# Alpine Linux and NuraOS

Choose the Alpine 3.23 APK and matching `.rsa.pub` file for your architecture from [GitHub Releases](https://github.com/YoungLionOrganization/Calendar/releases/latest). Verify both files against `SHA256SUMS`. A phone running NuraOS typically uses the `aarch64` build.

```sh
doas install -m 644 younglion-calendar-0.2.2-alpine-3.23-aarch64.rsa.pub /etc/apk/keys/
doas apk add ./younglion-calendar-0.2.2-alpine-3.23-aarch64.apk
```

Remove the package with `doas apk del younglion-calendar`. For other Alpine branches, the repository's [NuraOS workflow](../../.github/workflows/nuraos-arm64.yml) can build an ARM64 APK against the branch used by the device. The Alpine package is only for Alpine-based Linux. Android installation is covered in the [Android guide](android.md).

The ARM64 workflow uses a fresh signing key for each run. It ships the matching public key and verifies installation, the AArch64 executable, an offscreen smoke test, and removal in an Alpine container. Its checksums cover the APK, public key, and build information. Confirm the Alpine branch, Qt and Wayland behavior on your NuraOS device before relying on the package.
