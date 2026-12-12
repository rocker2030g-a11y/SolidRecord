# SolidRecord

A personal Flutter notebook with warm paper colors and responsive layouts for phones, tablets, and desktops.

## Features

- Create and edit notes in a dedicated editor with word and character counts.
- Search note titles, content, and categories as you type.
- Delete notes with confirmation and protect unsaved edits when leaving the editor.
- Organize with Personal, Work, and Ideas categories, five colors, and pins.
- Archive and restore notes, switch between grid and list layouts, and sort by title or last edit.
- Persist notes locally using `shared_preferences`. Six editable example notes appear on first launch only.
- Branded native launch screens and a brief animated Flutter splash using the supplied SolidRecord logo. Reduced-motion settings skip the animation.

## Run

Use Flutter 3.50 or newer with Dart 3.14.3 or newer.

```sh
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a device and run `flutter run`. iOS requires macOS and Xcode. For Windows, install the Visual Studio C++ desktop workload and enable Windows Developer Mode for plugin symlinks, then run `flutter run -d windows`.

## Check and build

```sh
flutter analyze
flutter test
flutter build web
```

Tests cover creating, editing, searching, deleting, persistence after reload, pinning, archiving, restoration, and mobile editing with the keyboard open.

Notes stay on the current device or browser origin. There is no account or cloud sync. Clearing app data or browser site storage removes the notes. The release website is generated in `build/web`.

## Branding

The original logo is in `assets/branding/solidrecord.png`. To regenerate launcher icons and native splash screens after replacing it:

```sh
dart run tool/prepare_branding.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Rebuild and reinstall the app to see launcher icon changes. Android, iOS, web, and Windows icons are generated; native launch screens are generated for Android, iOS, and web. The animated Flutter splash runs on every supported platform.

## Git

Commit application source, assets, tests, platform projects, `.metadata`, and `pubspec.lock`. The lockfile keeps dependency versions consistent across checkouts. Keep Flutter's Windows plugin registration files tracked as part of the platform project.

The ignore files exclude build output, tool caches, IDE state, local SDK paths, environment files, and signing credentials. Use `.env.example` for sanitized environment examples. Keep signing credentials outside Git and distribute release packages separately.

Before committing, review the staged files:

```sh
git add .
git diff --cached --stat
git diff --cached --check
```

After cloning, run `flutter pub get` to restore dependencies and generated local configuration. `.gitattributes` normalizes source line endings while preserving binary assets.
