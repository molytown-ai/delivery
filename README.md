# efood_multivendor_driver

A new Flutter application.

## Android 15 & 16KB Page Support
This app is configured to support Android 15 and 16KB page sizes.

### Verification
After building your APK or App Bundle, verify 16KB alignment using `zipalign`:
```bash
zipalign -vv 16 <path_to_apk>
```

Key configurations applied:
- AGP 8.4.2 / Gradle 8.7
- Target SDK 35
- `extractNativeLibs="false"`
- `useLegacyPackaging = false`

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://flutter.dev/docs/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://flutter.dev/docs/cookbook)

For help getting started with Flutter, view our
[online documentation](https://flutter.dev/docs), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
