# Sudoku-TUI

An ad-free Sudoku game for Android with four difficulty levels, pencil marks, guided hints, sound effects, and automatic save and resume.

## Install

Download [Sudoku 1.2.0 for Android](bin/sudoku-flutter-1.2.0.apk). Older builds are available on the [Releases](https://github.com/Aditya-as-rgb/Sudoku-TUI/releases) page.

## Build the Flutter app

With Flutter and the Android SDK installed, run:

```sh
cd flutter_sudoku
flutter pub get
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk` inside `flutter_sudoku/`.
