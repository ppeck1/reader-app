# reader

A small, local-only Android text editor for ordinary text files.

`reader` was built for a simple reason: opening and editing a Markdown file, JSON file, code file, or plain text note on a phone should not require an ad-heavy editor, an account, or a cloud service.

The Android v0.1 release is intentionally narrow. It opens user-selected files through Android's system document picker, edits them locally, and writes changes back to the selected document.

## Installation

Download the latest APK from the [Releases](https://github.com/ppeck1/reader-app/releases) page and install it on your Android device (Android 8.0+). Android may ask for permission to install apps from the file manager or transfer tool used to open the APK. See `release/INSTALL.txt` for detailed installation instructions.

## Screenshots

<p align="center">
  <img src="assets/reader-home.jpg" width="260" alt="reader home screen">
  <img src="assets/reader-editor.jpg" width="260" alt="reader editor screen">
  <img src="assets/reader-settings.jpg" width="260" alt="reader settings screen">
</p>

## Current features

- Open existing text files through the Android system document picker.
- Create a new text file and save it to a user-selected location.
- Edit and save the selected document in place.
- Save the current text as a new file.
- Reopen recently accessed documents.
- Search within the current file.
- Detect unsaved changes and confirm before leaving the editor.
- Keep a local recovery draft while edits are in progress.
- Handle arbitrary UTF-8 text rather than a fixed list of filename extensions.

Examples include:

```text
.txt
.md
.json
.jsonl
.html
.css
.js
.py
.yaml
.toml
.xml
.svg
.csv
.sh
.ps1
```

Extensionless text files also work.

## Privacy model

`reader` is designed to remain local-only.

- No ads.
- No analytics SDK.
- No account or login.
- No cloud synchronization.
- No network permission.
- No broad storage permission.

On Android, the app uses the Storage Access Framework. The user explicitly chooses a file through the operating system picker, and the app retains access to that selected document rather than requesting unrestricted access to device storage.

## Scope

`reader` is a compact text editor, not a mobile IDE.

The current release does not include:

- Syntax highlighting
- Markdown preview
- Multi-tab editing
- Folder workspaces
- Git integration
- Code execution
- Cloud synchronization
- Rich-text formatting

## Android release

The current working target is Android v0.1.

**Download**: The latest release APK is available in the [Releases](https://github.com/ppeck1/reader-app/releases) section.

**Local build**: The project produces a sideloadable release APK located at `release/reader-android-v0.1.0.apk`. Android may ask for permission to install an app from the file manager or transfer tool used to open the APK. See `release/INSTALL.txt` for installation instructions.

## Build from source

### Requirements

- Flutter stable
- Android SDK configured for Flutter
- A compatible Android JDK available through Flutter's Android toolchain
- Windows PowerShell for the included release helper

### Windows release build

From the repository root:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
.\scripts\build_android_release.ps1
```

The helper performs:

```text
flutter clean
flutter pub get
dart format .
flutter analyze
flutter test
flutter build apk --release
```

Expected packaged APK:

```text
release\reader-android-v0.1.0.apk
```

Flutter's default release artifact is also generated beneath:

```text
build\app\outputs\flutter-apk\app-release.apk
```

## Architecture

The application uses a small Flutter UI layer and a thin Android Kotlin bridge.

```text
Flutter / Dart
  UI, editor state, recent files, search, draft recovery

Android / Kotlin
  Storage Access Framework picker
  Content URI read and write operations
  Persisted document permissions
```

This keeps the editor local and avoids broad filesystem permissions.

## Repository structure

```text
android/                 Android native bridge and build files
lib/
  controllers/           Editor state
  models/                Document and recent-file models
  screens/               Home, editor, and settings screens
  services/              Document I/O, preferences, and recovery storage
scripts/
  build_android_release.ps1
test/                    Flutter tests
integration_test/        Smoke test scaffold
assets/                  README screenshots
release/                 Release APK and installation guide
```

## Status

Android v0.1 is working as a sideloaded APK.

The next useful work is refinement rather than expansion: stronger widget tests, cleanup of Android toolchain deprecation warnings, and optional editor features only after the small local-only core remains stable.
