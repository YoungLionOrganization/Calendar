# Release procedure

Calendar separates artifact builds from publication. Both workflows run manually from `main`.

1. Update the version in root `CMakeLists.txt`, `Calendar/Constants.qml`, and the native packaging recipes. Update the AppStream release entry and increment the Android version code for an Android release. Add English release notes at `docs/releases/vX.Y.Z.md`.
2. Push the candidate commit to `main` and wait for **Linux build and smoke tests** to pass on that commit.
3. Run **Build Release Artifacts** from `main`. It produces the source tarball and Arch x86_64 package, then records their checksums and source commit in the release candidate. Select the Android option to include a signed arm64 APK.
4. Copy the successful artifact run's numeric ID from its GitHub Actions URL. Run **Publish Release** with that ID in `validate` mode. You can pass the full commit SHA as `source_sha`. Validation checks Linux CI for that commit and verifies the source archive, expected asset names, and build checksums.
5. Run **Publish Release** with the same inputs in `publish` mode. It stages the files in a draft, verifies the complete asset list and GitHub's SHA-256 digests, and publishes the verified draft. A new commit on `main` requires a new artifact build. An existing tag blocks publication.

The Android build option requires `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`, and `ANDROID_KEY_PASSWORD` in GitHub Actions secrets. Use a persistent signing key to support future in-place upgrades. The source and Arch build require no signing secrets.

If upload fails, rerun `publish` with the same candidate to resume the draft for that commit. Keep the versioned release notes accurate about distributions, architectures, and tests that are included.
