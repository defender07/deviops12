# Flutter DevOps Task Manager

A local-first task manager built with Flutter, Material 3, Provider, and SharedPreferences. Tasks are stored on the current device; no backend, account, or external database is used.

## Requirements

- Flutter stable with Web and Android platform support enabled
- Android SDK configured for release APK builds

## Run locally

```powershell
flutter pub get
flutter run -d chrome
```

To run on Android, connect a device or start an emulator and use `flutter run`.

## Verify and build

```powershell
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```

The production Web site is generated in `build/web/`. The Android release APK is generated under `build/app/outputs/flutter-apk/`.

## Features

- Create, edit, complete, search, filter, and delete tasks
- Dashboard counts for all, pending, and completed tasks plus completion percentage
- Responsive desktop navigation and mobile navigation
- Light and dark themes
- Local task restoration after a browser refresh or application restart