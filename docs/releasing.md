# Releasing Calendar

1. Update the version in `CMakeLists.txt`, `Calendar/Constants.qml`, the native package recipes, and the AppStream metadata. Increment the Android version code. Write release notes in `docs/releases/vX.Y.Z.md`.
2. Push the candidate to `main`. Run **Build Release Artifacts** from that branch and wait for the build and Linux CI to pass on the same commit.
3. Run **Publish Release** in `validate` mode. Enter the candidate's build run ID and optionally its full commit SHA. The workflow compares the source archive, checks every expected filename, and verifies the package checksums.
4. Run **Publish Release** in `publish` mode with the same run ID. The workflow requires signed Android assets. It verifies the exact asset list and GitHub's SHA-256 digests on the draft before publishing it.

## Android signing

The build uses the certificate fingerprint in `packaging/android/release-cert.sha256`. Set `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`, and `ANDROID_KEY_PASSWORD` in the repository's Actions secrets. Keep the key and password in a secure backup. Updates distributed outside Google Play must use the same signing certificate.

Without those secrets, the build workflow creates an unsigned Android candidate for a release operator. After the candidate passes validation, the key holder can sign the APKs and AAB on a machine with Android Build Tools and the JDK. Run `packaging/release/android-sign.sh dist` in a checkout of the exact candidate commit with the key path, alias, and passwords in the shell environment. Recompute `SHA256SUMS` and verify it after signing. The same `packaging/release/publish-draft.sh` used by Actions stages and verifies the public assets from `dist` once the operator supplies `VERSION`, `GITHUB_SHA` and `GITHUB_REPOSITORY`.

## Package checks

Native Linux jobs install and start the package in its target distribution. AppImage and Flatpak jobs start the packaged application. Windows jobs run the installed and portable apps. macOS jobs start the application from a mounted DMG. Android builds verify the package ID, version and ABIs. Android device tests and macOS notarization require separate steps.
