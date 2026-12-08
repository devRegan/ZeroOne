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

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and the
Android SDK, then run:

```sh
flutter pub get
flutter run
```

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
