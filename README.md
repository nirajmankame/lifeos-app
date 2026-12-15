# LIFEOS – Personal Health Coach (Flutter Android App)

Offline-first Android personal health and lifestyle coaching application built from the approved LIFEOS Stitch export.

## Toolchain Requirements
- Flutter SDK (>= 3.22) & Dart SDK (>= 3.4)
- Android SDK (API 35, minSdk 24) & JDK 17

## Build & Run
1. If Gradle wrapper (`gradlew`) is not yet generated for your local Flutter SDK, run:
   ```bash
   flutter create . --platforms=android --org com.lifeos --project-name lifeos_app
   ```
   *(Keep the custom `AndroidManifest.xml`, `build.gradle.kts`, and `MainActivity.kt` if prompted.)*
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run unit & widget tests:
   ```bash
   flutter test
   ```
4. Build release APKs (split per ABI for minimal size):
   ```bash
   flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/debug-info
   ```
