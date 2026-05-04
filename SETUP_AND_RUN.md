# Setup and Run Guide

This guide explains how to run `syrian_bank` after downloading the code from GitHub.

## 1) Prerequisites

- Flutter SDK installed and added to PATH
- Dart SDK (comes with Flutter)
- A supported target platform:
  - Windows desktop (recommended for this project)
  - Android emulator/device
- Git installed

Check your environment:

```powershell
flutter doctor
```

Fix any issues reported by `flutter doctor` before continuing.

## 2) Clone the Project

```powershell
git clone <YOUR_REPO_URL>
cd syrian_bank
```

## 3) Install Dependencies

```powershell
flutter pub get
```

## 4) Generate Localization Files

```powershell
flutter gen-l10n
```

## 5) Verify Project Health

```powershell
flutter analyze
```

Expected result: `No issues found!`

## 6) Run the App

### Run on Windows desktop

```powershell
flutter run -d windows
```

### Run on Android

```powershell
flutter run
```

(Choose your emulator/device if prompted.)

## 7) Default Login Accounts

Use one of these test accounts:

- `cashier` / `123456`
- `auditor` / `123456`

## 8) Build APK (Android)

```powershell
flutter build apk
```

Output path:

`build/app/outputs/flutter-apk/app-release.apk`

## 9) Common Issues

### A) `databaseFactory not initialized`

This is already handled in `main.dart` for desktop using `sqflite_common_ffi`.
If you still see it, run:

```powershell
flutter clean
flutter pub get
flutter run -d windows
```

### B) Windows linker error `LNK1168` (exe locked)

Another running app instance is locking the executable.
Close the app window, then run again:

```powershell
flutter run -d windows
```

### C) Localization warnings about metadata

Project uses `l10n.yaml` with:

- `required-resource-attributes: false`

So metadata warnings should be suppressed.

## 10) Useful Commands

```powershell
flutter clean
flutter pub get
flutter gen-l10n
flutter analyze
flutter run -d windows
```
