# ZeroOne Project Details

**Updated:** 2026-12-08  
**Project:** ZeroOne  
**Workspace:** `/home/regan/Desktop/ZeroOne`  
**Android application ID:** `com.zeroone.makerhub`

## Overview

ZeroOne is a Flutter Android app for creating hardware projects and
controlling or monitoring Arduino-, ESP32-, and ESP8266-based devices. Its
planned features and acceptance criteria are defined in
[`PROJECT_ZeroOne.md`](./PROJECT_ZeroOne.md), the authoritative specification.
Keep that specification unchanged.

Software for Parts 1–18 is present: the app foundation and navigation,
project persistence, connection abstraction, Bluetooth/Wi-Fi/USB serial
transports, protocol parsing and command building, dashboard widgets and
editor, the sensor monitor with charts/session logging/export, and the project
terminal with raw RX/TX, ASCII/HEX, filters, and saved quick commands. Part 13
adds camera preview, configurable JPEG output, MJPEG hosting, TCP, WebSocket
and HTTP push, snapshot capture, a foreground service, and ESP32 and Python
examples. Part 14 adds six ready-made ESP32 project templates, matching
dashboards/protocol bindings/pinout notes, project-linked sketches, and a
browsable, copyable Code Library. Part 16 extends it with editable C++ source,
sketch metadata, import/export/share/copy actions, and dashboard generation.

The project is **not yet hardware-accepted**. Software implementations and
hardware verification are separate statuses. Mock and local-network tests do
not replace testing with physical devices. Part 18 software hardening is
implemented; final store signing and full hardware/performance acceptance
remain pending.

## Part-by-part implementation record

### Part 0 — Master context

Requirements and engineering guidance for the project. This is specification
material, not a separate app feature.

### Part 1 — Project foundation

The Flutter application structure, navigation, shared utilities, and app
entry point are present.

### Part 2 — Design system and navigation

The app includes a shared Material design system, themes, reusable UI
components, and primary navigation.

### Part 3 — Persistence and project data

Projects and their dashboard and connection settings are persisted. Project
management, import/export, and persistence behavior have automated test
coverage.

### Part 4 — Connection abstraction and permissions

Hardware connections use a common connection layer, with connection
management, a mock transport, and permission flows. Automated tests cover
connection-manager and permission behavior.

### Part 5 — Bluetooth

BLE and Bluetooth Classic software transports and device selection are
present. Automated checks have passed. A live exchange with a physical HC-05,
HC-06, or ESP32 has not been verified.

### Part 6 — Wi-Fi transports

TCP, UDP, WebSocket, HTTP, and MQTT transports are implemented behind the
connection layer. The app includes mDNS discovery, manual host entry, Wi-Fi
provisioning, timeout/error handling, and ESP32 example sketches.

The optional subnet scan is implemented. It is opt-in, limited to private
IPv4 networks and 256 hosts per scan, and probes common TCP ports only. It
does not scan UDP and does not replace mDNS or manual host entry.

Local automated tests cover Wi-Fi transport behavior. On 2026-12-06, TCP and
WebSocket passed local loopback echo checks; MQTT publish/subscribe passed
against a local Mosquitto broker at QoS 1. These checks do not prove
communication with a physical ESP32. Physical TCP, WebSocket, and MQTT
acceptance remains pending, as do physical checks for the other Wi-Fi
transports and discovery.

### Part 7 — USB serial

Android USB device discovery, permission handling, attach/detach events,
serial settings, DTR/RTS, and optional connect-on-attach are implemented.
`examples/part7/usb_serial_echo.ino` is available for hardware testing.

Fake-gateway tests cover serial data exchange and configuration. They do not
verify OTG power, Android USB host behavior, or a physical Arduino exchange.
Physical Uno/Nano acceptance remains pending.

### Part 8 — Protocol and parsing

The project includes line, key:value, CSV, JSON-lines, and fixed-size binary
parsers, plus plain-text, template, JSON, and binary command builders.
Protocol settings are stored with project data, and parsed values include a
name, value, unit, and timestamp.

Tests cover partial and malformed input, parsing, and command building. The
2026-12-06 audit added supported-checksum-width validation, strict configured
byte order, and CRC16-Modbus low-byte-first ordering.

Dedicated editors for key/value mappings, CSV headers/units, JSON units, and
binary fields remain incomplete. Project settings expose the incoming format
and numeric-line name/unit used by Part 11.

### Part 9 — Dashboard widgets

Control and display widgets include buttons, switches, sliders, joystick,
D-pad, text and color controls, dropdowns, values, gauges, progress, LEDs,
charts, and logs. A MockConnection dashboard exercises commands and incoming
data. Invalid slider ranges render safely.

The dashboard chart is a placeholder; full visualization and data logging
belong to Part 11's separate Sensor Monitor screen.

### Part 10 — Dashboard editor

The editor supports widget creation, movement, resizing, settings, deletion,
duplication, pages, undo/redo, layout locking, and persistence. Automated
tests cover editing and reopening a saved layout. Settings reject invalid
numeric input and slider ranges before saving.

Separate portrait and landscape layouts were optional and were not added; the
same grid adapts to orientation.

### Part 11 — Sensor data monitoring

The project dashboard links to a Sensor Monitor screen that consumes parsed
numeric data from the active project connection. It supports multiple selected
series, a rolling auto-scaled line chart, pause/resume, pinch zoom and drag
pan, a gauge, min/max/average statistics, and threshold alerts with vibration
and an in-app notification. Each project's selected series are saved with its
project settings.

Logging creates local database sessions and stores samples at no more than
four per second per selected series. Sessions can be reopened and charted;
CSV and JSON exports are shared through Android's share sheet. A simulated
ultrasonic stream exercises the chart, logging, and history without physical
hardware. `examples/part11/ultrasonic_distance.ino` streams numeric HC-SR04
distance readings for an ESP32 or Uno at 115200 baud. The project form includes
the numeric-line parser name and unit settings.

Automated tests cover database migration, session/sample persistence, export
formatting, saved bindings, and demo-stream logging/downsampling. The physical
HC-SR04 and USB-OTG exchange has not yet been verified.

### Part 12 — Terminal

The project dashboard links to a terminal screen that uses the shared
connection manager's raw-byte stream, so incoming bytes from all configured
transports are displayed without interfering with parsed-data consumers.
The console shows timestamped, color-coded RX/TX entries; supports ASCII and
HEX views and sends, None/NL/CR/CR+NL line endings, search, RX/TX filters,
auto-scroll, clear, copy, and saving logs to a file. Recent sends are available
from the send box, and saved quick-command chips persist with each project.

Incoming chunks are batched before rendering, with bounded pending input and
an 1800-entry console history. The mock transport can exercise terminal
send/receive behavior without physical hardware. Automated tests cover codec
edge cases, raw-byte forwarding, mock send/receive, search, and quick-command
persistence. Physical Bluetooth, Wi-Fi, and USB serial terminal exchanges
remain pending.

### Part 13 — Phone camera sharing

The Camera screen provides a camera preview and controls for QVGA, VGA, 720p,
1080p, and custom output dimensions; FPS; JPEG quality; front/back camera;
grayscale; rotation; horizontal flip; and a lower-bandwidth preset. YUV420
conversion, transforms, resizing, and JPEG encoding run in a worker isolate.
Frame processing is throttled and drops incoming frames while a previous
frame is being encoded.

Sharing modes include an MJPEG HTTP server (`/stream`, `/snapshot`,
`/health`), TCP with a four-byte big-endian JPEG length prefix, WebSocket
binary JPEG messages, HTTP POST image uploads, and one-shot snapshot capture.
Live UI stats show FPS, bitrate, and connected clients. On Android, sharing
starts a camera-type foreground service with an ongoing notification and wake
lock. The user must grant camera and applicable notification/local-network
access. The server has no authentication and is intended only for a trusted
local network.

`examples/part13/esp32_mjpeg_reader.ino` demonstrates reading the phone's
MJPEG HTTP stream, and `examples/part13/opencv_mjpeg_client.py` displays it
with Python/OpenCV. Local tests cover frame conversion, settings, server
routes, TCP/WebSocket/HTTP push, permissions, and camera UI controls. These
software checks do not verify a physical phone camera, Android background
behavior, or end-to-end operation with an ESP32/PC.

### Part 14 — Ready-made project templates

The new-project form offers RC Car, Drone, Ultrasonic/Environmental Monitor,
LED/Relay Home Controller, Robot Arm, and Camera Robot templates. Choosing one
prefills the project name, ESP32 board type, notes/pinout, key-value protocol
settings, sensor bindings where applicable, dashboard pages, and widget
commands. The dashboard and its matching Arduino C++ sketch are stored
together through project-bundle persistence; the sketch is visible and
copyable from the global Code Library.

The templates provide vehicle drive controls and sensor display; drone
sticks, battery/altitude/attitude readouts, and arm/disarm confirmation;
environment charts/gauge/log widgets with selected sensor bindings; relay
switches and daily schedule-hour controls; five servo sliders and Home/Work
poses; and drive controls paired with the phone's Part 13 camera stream.
The relay sketch uses Wi-Fi/NTP with UTC as its default schedule offset and
requires local credentials. The robot-arm sketch uses ESP32Servo.

The Drone sketch is deliberately a telemetry/control demo only: it does not
drive motors, is not a flight controller, and does not implement flight
failsafes. The notes explicitly require a real flight controller to disarm on
timeouts, low battery, or link loss. Relay/motor/servo wiring notes include
power and electrical safety guidance.

Automated tests cover all six templates, their widget bindings/command names,
template selection and prefilled notes, persistence of the project and its
sketch together, Code Library display, and confirmation before safety-critical
switch commands. No supplied sketch has been compiled or run on a physical
board yet.

### Part 15 — Phone sensors as inputs and outputs

The dashboard now has a configurable Phone Sensor widget. Tilt mode fuses
accelerometer and gyroscope readings, requires the user to calibrate a neutral
position before it sends steering commands, and supports a dead zone,
sensitivity, and X/Y inversion. Commands are rate-limited and use configurable
templates; the widget sends its stop template when it leaves view, its route is
covered, or the app pauses. It restarts sensor streams only while visible and
the app is active.

The Phone Sensor can also stream GPS coordinates or microphone level into
command templates. Voice recognition maps explicitly configured phrases to
commands; unrecognized speech is never sent as a command. Its controls can
toggle the phone flashlight and trigger vibration. Runtime permissions and
platform errors are surfaced in the widget. The RC Car template now includes a
Tilt steering widget using the matching `DRIVE {x},{y}` command and
`DRIVE 0,0` stop command.

Automated tests cover command-value mapping, calibration, persistence,
source-specific command defaults, voice-command mapping, route visibility,
stop-on-pause behavior, and the RC Car template. Physical RC-car steering and
device-level GPS, microphone, voice, flashlight, and vibration acceptance
remain pending.

### Part 16 — Arduino / ESP code manager

The Code Library now stores editable `.ino`, `.cpp`, and `.h` sketches with
title, filename, board, tags, project link, notes, wiring notes, and library
list. Users can import source files, paste code, receive source files or text
through Android share intents, edit C++ with syntax highlighting, export or
share a source file, and copy code to the clipboard.

The project dashboard has a Generate Arduino sketch action. It reads command
templates from dashboard controls and sensor bindings from dashboard sensor
widgets and project bindings, then generates a starter for USB/UART serial,
ESP32 Bluetooth Classic serial, or a Wi-Fi WebSocket server. Generated sensor
output uses the project’s key names; hardware-specific reads and actions are
clearly marked as TODOs. Template sketches also retain their source filename,
wiring notes, notes, and included library list as separate metadata.

Automated tests cover generated command handlers and sensor output, serial
and WebSocket output shapes, sketch metadata serialization, Code Library
editing, and template metadata. Compilation/upload to physical Arduino/ESP
boards and third-party source-file sharing remain pending.

### Part 17 — Reliability and safety

Settings persist theme, locale preference (System or English; interface
strings are currently English), default serial baud rate, auto-reconnect
master switch, haptics, keep-screen-on, sensor-log retention,
metric/imperial dashboard units, and safety/heartbeat preferences.
Sensor logs older than the selected retention period are pruned on startup and
when the period changes. All-data backup/restore covers projects, code
snippets, sensor sessions/samples, theme, and app settings; secure connection
credentials are deliberately excluded. Anonymous diagnostics are off by
default; this version does not upload diagnostic data.

On Android, active connections start a `connectedDevice` foreground service
with a persistent notification and a Disconnect action routed back to the
connection manager. The project dashboard keeps a STOP action visible; it
sends configured widget stop templates, or the configured global stop command
when none exist. Sending stop on manual disconnect and app pause is
configurable. Optional heartbeat packets are disabled by default to avoid
injecting unknown protocol data; configure the payload and interval only when
the connected firmware handles it. Firmware must implement its own timeout
and safe output state because an app-side heartbeat alone cannot guarantee
hardware failsafe behavior. The drone template remains a telemetry demo, not
a flight controller.

Automated tests cover emergency-stop routing, stop-before-disconnect,
heartbeat transmission, and backup/restore with credential exclusion. On
2026-12-08, `flutter test` passed **104 tests**, `flutter analyze` reported
**no issues**, and the Android ARM64 debug APK built successfully. Physical
Android background/notification behavior and device-level firmware failsafe
operation still require acceptance on target hardware.

### Part 18 — Hardening and release

The test suite includes parser and repository unit coverage, key-screen widget
tests, connection-manager safety/reconnect tests, and an Android integration
test that connects to `MockConnection`, exchanges a payload, and disconnects.
The dashboard mock-connection widget test also exercises the visible app flow.
Flutter localization generation is configured with ARB resources and generated
delegates; English is the only bundled translation. First launch shows a
three-step welcome/safety guide, and Settings links to Help with connection,
safety, backup/privacy, troubleshooting, and permission guidance.

Unhandled Flutter and asynchronous errors are routed to the Flutter/device
logs, and failed widgets display a safe fallback instead of a blank error
surface. No diagnostic data is uploaded; the optional anonymous diagnostics
preference remains off by default. Dashboard icon/button targets were raised
to at least 48 dp. Camera processing already uses a worker isolate and
throttles/drops frames while busy.

Android release builds enable R8/resource shrinking and keep rules for the
app's native activity/services. The app icon is configured and the native
launch screen now uses it. `android/key.properties` is ignored by Git and can
provide a production upload key; without it, release builds use the local
debug key for device testing only. Never publish a debug-signed APK or commit
the upload keystore/passwords.

The connected V2520A/Android 17 phone accepted the ARM64 release APK and
launched ZeroOne. An Android `gfxinfo` sample after startup reported one
12 ms rendered frame and zero missed vsyncs; this is only a smoke sample, not
a representative dashboard/camera performance profile. The device integration
test exposed and led to a fix for a foreground-service start/stop race: stop
requests are now handled by the service itself, which promotes before removing
its notification. The test case reported a pass before the old teardown crash;
the post-fix runner did not return a result in this environment. Full
dashboard/camera frame, memory, battery, and extended background testing still
needs representative use on the physical phone.

On 2026-12-08, `flutter test` passed **106 tests**, `flutter analyze` reported
**no issues**, and the minified ARM64 release APK built successfully and was
installed/launched on the connected phone. The release fallback is debug
signed because no production keystore was supplied; the APK is suitable for
device testing, not Play Store submission.

#### Play Store release checklist

- Create and securely back up a production upload keystore; set its path,
  passwords, and alias in ignored `android/key.properties`.
- Confirm the permanent application ID, release version/build number, app
  name, icon, splash screen, and Play target-API requirements.
- Build and verify a release AAB using the production signing key, then test
  it through Play internal testing on supported Android versions/devices.
- Prepare store listing text, screenshots, feature graphic, support contact,
  privacy policy, content rating, data-safety declarations, and app access
  instructions.
- Review every runtime permission, foreground-service use, privacy disclosure,
  and third-party SDK declaration; confirm diagnostic collection remains
  disabled unless its behavior and consent flow change.
- Run release smoke tests for project CRUD/backup restore, each enabled
  transport, camera sharing, notifications, STOP/failsafe settings, and crash
  recovery. Complete physical board and firmware safety checks before claiming
  hardware support.

## Deferred and unverified work

### Hardware acceptance still required

These are not confirmed by mock transports, local endpoints, emulators, or a
successful APK installation.

- **Part 5 — Bluetooth:** Test BLE with a physical ESP32 and Bluetooth
  Classic/SPP with a physical HC-05/HC-06 or other supported board.
- **Part 6 — Wi-Fi:** Verify the ESP32 joins the intended Wi-Fi network, then
  test TCP, WebSocket, and MQTT end to end with the supplied sketches. Also
  verify UDP, HTTP, mDNS/manual IP, and provisioning on the target network.
- **Part 7 — USB serial:** Connect an Arduino Uno/Nano through OTG, grant USB
  permission, and exchange serial data. Verify the phone's USB host mode and
  OTG power/data with the actual cable, adapter, and board.
- **Part 11 — Sensor monitoring:** The built-in simulated distance stream and
  automated session/export tests pass. Upload
  `examples/part11/ultrasonic_distance.ino`, connect an HC-SR04 over USB-OTG,
  and verify real distance readings on the target phone. Use a voltage divider
  on the 5 V ECHO signal when connecting to an ESP32.
- **Part 12 — Terminal:** Verify live RX/TX terminal behavior with physical
  Bluetooth, Wi-Fi, and USB serial devices on the target phone.
- **Part 13 — Camera sharing:** Install the current APK on the target phone,
  grant camera and network permissions, then verify live preview, background
  streaming/notification, and a real MJPEG client on the same Wi-Fi network.
  Test the supplied ESP32 sketch or Python client end to end. The unauthenticated
  MJPEG server should only be used on a trusted local network.
- **Part 14 — Templates:** Compile/upload each generated sketch with the noted
  ESP32 libraries and wiring, then check each dashboard against its board. The
  Drone sketch is only a safe telemetry demo, not flight-control software;
  never use it to fly or connect propellers.
- **Part 15 — Phone inputs/outputs:** On the target phone, connect the RC Car
  project to its board, lift the car's wheels clear of the surface, calibrate
  the Tilt steering widget, and verify steering plus stop-on-hide behavior.
  Then check GPS, microphone level, mapped voice commands, flashlight, and
  vibration permissions/actions on the device.
- **Part 16 — Code manager:** Generate a sketch from a project dashboard,
  copy it into Arduino IDE, and compile/upload for the selected board and
  transport. Verify source-file import, Android sharing, and wiring/library
  metadata on the target device.

Hardware state such as a board's current IP address, phone-to-board
connectivity, or USB power can change. Check it again during acceptance; do
not rely on old terminal output.

### Deferred or intentionally incomplete items

- **Part 8 settings UI:** Dedicated editors for key/value mappings, CSV
  headers/units, JSON units, and binary fields remain incomplete.
- **Part 9 charts:** The dashboard chart widget remains a placeholder. Part 11
  implements a separate Sensor Monitor with live charts, logging, statistics,
  and export.
- **Part 10 orientation layouts:** Separate portrait and landscape layouts
  were optional and are not implemented. The dashboard uses one adaptive grid.
- **Part 17 hardware acceptance:** Verify the connection notification,
  background retention, and notification Disconnect action on a physical
  Android phone with the supported transports. Verify each device's configured
  STOP and firmware watchdog behavior on hardware; heartbeat support must be
  implemented in the connected firmware.
- **Part 18 final acceptance:** Run the integration test to completion on the
  target phone and profile representative dashboard/camera workloads for
  frame time, memory, and battery drain. This device's one-frame startup
  `gfxinfo` sample does not close those performance checks.
- **Previously omitted Part 6 feature:** The optional subnet scan has since
  been implemented. It is opt-in, limited to private IPv4 addresses and 256
  hosts, and probes common TCP ports. It does not scan UDP and does not replace
  mDNS or manual host entry. Automated tests cover its bounds and results;
  physical verification remains part of Part 6 hardware acceptance.

## Part 14 baseline verification

Run on 2026-12-06 after Part 14:

- `flutter test`: **89 tests passed**.
- `flutter analyze`: **no issues found**.
- Python example syntax check passed.
- `flutter build apk --debug --target-platform android-arm64`: succeeded.
- The ARM64 APK was installed and launched on the connected Android phone
  (`10AFBT01MG004CX`, Android 17); the app process was confirmed running.
- Physical camera streaming, all template sketch compile/upload checks, and
  board acceptance remain pending. Terminal behavior is covered by
  mock-transport and codec tests; physical terminal transport operation and
  physical ultrasonic operation are also not verified.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`.

Automated tests and a successful Android build do not count as physical
hardware acceptance. The software verification above does not close the
hardware acceptance items listed here.

## Part 15 verification

Run on 2026-12-08:

- `flutter test`: **95 tests passed**.
- `flutter analyze`: **no issues found**.
- `flutter build apk --debug --target-platform android-arm64`: succeeded.
- The APK was installed and launched on `V2520A` (Android 17); the app process
  was confirmed running.
- Physical tilt steering with an RC car and device-level GPS, microphone,
  speech recognition, flashlight, and vibration checks remain pending.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`.

These checks verify the software build and app launch, not physical hardware
acceptance.

## Part 16 verification

Run on 2026-12-08:

- `flutter test`: **99 tests passed**.
- `flutter analyze`: **no issues found**.
- `flutter build apk --debug --target-platform android-arm64`: succeeded.
- The APK was installed and launched on `V2520A` (Android 17).
- Simulated Android `ACTION_SEND` text shares opened the sketch editor both
  from a cold start and while the app was already running. Third-party source
  file sharing was not physically tested.
- Copying generated code into Arduino IDE and compiling/uploading on physical
  Arduino/ESP boards remain acceptance checks.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`.

## Resume checklist

1. For Part 5, test BLE and Bluetooth Classic with physical boards.
2. For Part 6, verify ESP32 Wi-Fi association and test TCP, WebSocket, and
   MQTT end to end; then check the other transports and discovery.
3. For Part 7, connect an Uno/Nano by OTG and verify permissions and serial
   data exchange.
4. For Part 11, upload `examples/part11/ultrasonic_distance.ino`, configure
   `distance_cm` in the project, and verify live HC-SR04 readings over OTG.
5. Exercise Part 12's terminal with physical Bluetooth, Wi-Fi, and USB serial
   transports.
6. Install the Part 13 APK, test camera permissions and background operation,
   then verify the stream with the supplied ESP32 or Python client over Wi-Fi.
7. Record each result as software-tested, hardware-tested, or still pending.
8. Compile/upload the Part 14 templates using their listed libraries/pinouts
   and confirm the matching dashboard behavior on each board. Keep the Drone
   sketch as a bench-safe telemetry demo only.
9. For Part 15, connect the RC Car project to its board and safely verify
   calibrated tilt steering, the stop command, and the remaining phone
   input/output controls.
10. For Part 16, generate a sketch from a dashboard, copy it into Arduino IDE,
    and compile/upload it for the selected board and transport.
11. Verify Part 17 background-service notification, STOP, and firmware
    watchdog behavior on target hardware.
12. Complete Part 18's representative performance profile, Android integration
    test, production-key AAB, and Play internal-test checklist.

## Useful commands and paths

From the workspace root:

```sh
flutter test
flutter analyze
flutter build apk --debug --target-platform android-arm64
flutter test integration_test/mock_connection_flow_test.dart -d <device-id>
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/mock_connection_flow_test.dart -d <device-id>
flutter build apk --release --target-platform android-arm64
flutter build appbundle --release
adb devices -l
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Latest Part 18 release-test APK: `build/app/outputs/flutter-apk/app-release.apk`
(debug key; not for store publication).  
Latest debug APK: `build/app/outputs/flutter-apk/app-debug.apk`  
Part 6 ESP32 sketches: `examples/part6/`  
Part 7 USB serial sketch: `examples/part7/usb_serial_echo.ino`  
Part 11 ultrasonic sketch: `examples/part11/ultrasonic_distance.ino`  
Part 13 camera examples: `examples/part13/`  
Part 14 project sketches are saved in the Code Library when a template is
chosen; use the in-app pinout notes before wiring.

Do not store real Wi-Fi credentials, passwords, or other secrets in project
notes.
