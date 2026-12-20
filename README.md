# ZeroOne

ZeroOne is a Flutter app for organizing hardware projects and connecting an
Android phone to Arduino, ESP32, and ESP8266 devices. It brings project notes,
Arduino code, device connections, and live monitoring together in one app.

## Features

- Create and manage hardware projects, dashboards, and code sketches.
- Connect to devices over Bluetooth LE, Bluetooth Classic, Wi-Fi, or USB OTG
  serial.
- Monitor sensor data, save sessions, and use the built-in terminal.
- Use phone sensors and camera streaming in supported projects.

Hardware-dependent features require compatible devices and still need
real-device testing.

## Getting started

Install Git, the [Flutter SDK](https://docs.flutter.dev/get-started/install)
with Dart 3.14.0 or newer, and the Android SDK. To set up a fresh checkout:

```sh
git clone https://github.com/devRegan/ZeroOne.git
cd ZeroOne
flutter doctor
flutter pub get
flutter run
```

The Android SDK and a connected device or emulator are needed to run the
Android app. Building for iOS additionally requires macOS and Xcode. Generated
Flutter and platform build files are recreated by Flutter when needed; the
committed `pubspec.lock` keeps the resolved Dart dependencies consistent.
Do not add generated output such as `build/`, `.dart_tool/`, Gradle/Xcode
caches, or signing keys to Git. Private repositories are still subject to
GitHub file-size limits and should not contain credentials.

Run the automated tests with:

```sh
flutter test
```

Build a release APK with:

```sh
flutter build apk --release
```

## Project information

- **Developer:** Regan
- **Development:** Built with AI assistance.
- **Technology:** Flutter and Dart, with local SQLite storage.

For detailed specifications, implementation notes, and hardware testing
status, see [Project Details](<project details/PROJECT_DETAILS.md>).
