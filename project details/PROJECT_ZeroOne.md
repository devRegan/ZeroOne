# Flutter "ZeroOne" App: Part-by-Part AI Prompts

An Android app (Flutter) to control Arduino/ESP/any hardware project over Bluetooth, WiFi and USB wired. Dashboards, custom buttons, live data, phone camera sharing, project save/import/export.

**How to use:** Start a new chat. Paste PART 0 first (the master context). Then paste ONE part at a time. Don't move on until the previous part runs without errors. At the end of each part, ask the AI: "Give me a summary of the files created and any decisions made" and paste that summary into the next part's chat if you switch chats.

---

## PART 0: Master Context (paste first, every time)

```
You are a senior Flutter engineer helping me build "ZeroOne", an Android app
(target the latest Android SDK, Android 17; minSdk 26) that controls and monitors
Arduino, ESP32/ESP8266 and similar hardware projects.

CORE FEATURES (full product, we'll build it part by part):
- Connections: Bluetooth Classic (SPP/HC-05), BLE, WiFi (TCP, UDP, WebSocket,
  HTTP, MQTT), and USB OTG serial.
- Control: customizable dashboard with buttons, switches, sliders, joystick,
  D-pad, text input. Users can create/edit/delete/rearrange widgets.
- Monitoring: live sensor values, charts, gauges, logs, serial terminal,
  CSV export.
- Phone camera sharing: stream the phone camera to ESP/Arduino projects over
  WiFi with adjustable resolution, FPS and quality.
- Projects: create, save, delete, duplicate, import/export (JSON file),
  templates (RC car, drone, ultrasonic sensor monitor, etc.).
- Code library: store/import Arduino sketches, show/copy/share them.

RULES YOU MUST FOLLOW:
1. Build only the part I ask for. Do not implement future parts, but design
   interfaces so they plug in cleanly.
2. Use clean architecture: presentation / domain / data layers, feature-first
   folders (lib/features/...), Riverpod for state management, go_router for
   navigation, null-safe Dart, strong typing, no dynamic where avoidable.
3. Everything hardware-related goes behind abstract interfaces so transports
   are swappable and testable.
4. Always handle: permissions, disconnects, errors, loading and empty states,
   and dispose of streams/controllers properly.
5. Use current stable, well-maintained packages. Check that a package supports
   the latest Flutter and Android before using it, and tell me the exact
   pubspec lines and any AndroidManifest/Gradle changes needed.
6. Give complete, compilable files (no "..." placeholders). State the file path
   above each code block.
7. Keep the UI performant: const widgets, no unnecessary rebuilds, throttle
   high-frequency data streams.
8. At the end of each part give: (a) files created/changed, (b) how to run and
   test it, (c) known limitations, (d) what the next part will need.

Confirm you understand, then wait for Part 1.
```

---

## PART 1: Project Setup & Architecture

```
PART 1: Project foundation.

Create the project skeleton:
- Folder structure (feature-first, clean architecture) with a short explanation.
- pubspec.yaml with the base dependencies only: flutter_riverpod, go_router,
  freezed + json_serializable (+ build_runner), drift or isar (pick one and
  justify), shared_preferences, path_provider, permission_handler, logger.
- AndroidManifest.xml baseline, Gradle config for the latest SDK, app id, name.
- Core utilities: Result/Failure type, app-wide logger, constants, extensions.
- App entry (main.dart), ProviderScope, router with placeholder screens:
  Home (projects), Project Dashboard, Connections, Camera, Code Library, Settings.
- Dark/light theme skeleton.

Done when: app launches, can navigate between all placeholder screens.
```

---

## PART 2: Design System & Navigation UX

```
PART 2: UI design system.

- Material 3 theme with a "tech/maker" look (dark-first, accent color, rounded
  cards), with a theme switcher (system/light/dark).
- Reusable widgets: AppCard, StatusChip (connected/connecting/error),
  PrimaryButton, EmptyState, ErrorState, LoadingState, SectionHeader.
- Bottom navigation (Projects, Connect, Camera, Code, Settings).
- Responsive layout: phone portrait, landscape (important for controllers),
  and tablets.
- Orientation handling: dashboards can lock landscape.

Done when: all screens use the shared widgets and look consistent.
```

---

## PART 3: Data Layer (Projects, Database, Import/Export)

```
PART 3: Persistence.

Models (freezed + JSON):
- Project: id, name, description, icon, createdAt, updatedAt, board type
  (Arduino/ESP32/ESP8266/Other), connectionProfile, dashboardLayout, notes.
- ConnectionProfile: type, address/device id, port, baud rate, credentials,
  auto-reconnect flag.
- DashboardLayout: list of widget configs (stub; the widget types come in
  Part 9).
- CodeSnippet: id, title, language, content, board, tags, projectId?.

Features:
- Local database with repositories (create, read, update, delete, duplicate).
- Projects list screen: search, sort, swipe-to-delete with undo, long-press menu.
- Create/Edit project screen with validation.
- Export a project to a .json file (share sheet) and import from a file
  (file_picker), with schema version number, validation, and migration hook.
- Safe handling of malformed import files.

Done when: I can create, edit, delete, duplicate, export and import projects
and they persist after restarting the app.
```

---

## PART 4: Connection Abstraction Layer + Permissions

```
PART 4: Unified connection layer (no real transports yet beyond a Mock).

Design:
- abstract class DeviceConnection { connect(), disconnect(), Stream<Uint8List>
  incoming, send(Uint8List), Stream<ConnectionState> state, ConnectionType type }.
- ConnectionManager (Riverpod) that owns the active connection per project,
  handles auto-reconnect with exponential backoff, and exposes state.
- A MockConnection (echo + fake sensor data) for development without hardware.
- Permission flow for Android 17: Bluetooth (scan/connect), nearby devices,
  location if required, camera, notifications, local network access.
  Explain which permissions each transport needs and request them
  just-in-time with a friendly rationale screen.
- Connections screen: lists saved profiles, shows status, connect/disconnect.

Done when: the app connects to MockConnection, shows live status changes, and
reconnects automatically after a simulated drop.
```

---

## PART 5: Bluetooth (BLE + Classic)

```
PART 5: Bluetooth transports implementing DeviceConnection.

- BLE using flutter_blue_plus (or the current best package): scan with
  filters, show RSSI, connect, discover services, let the user pick the
  write/notify characteristics (save them in the profile), presets for common
  modules (HM-10, ESP32 BLE UART / Nordic UART).
- Bluetooth Classic SPP (HC-05/HC-06/ESP32 classic): paired device list,
  connect via SPP UUID, read/write streams. Use the best maintained package or
  a small platform channel if none is reliable, and explain the choice.
- Handle MTU, chunked writes, line-buffered reads, and clean disconnects.
- Device picker UI with scan results and saved devices.

Done when: I can scan, connect, send text and receive data from an HC-05
and an ESP32 BLE sketch. Also give me matching minimal Arduino/ESP32 test
sketches.
```

---

## PART 6: WiFi Transports

```
PART 6: WiFi transports implementing DeviceConnection.

- TCP client, UDP (send/receive), WebSocket, HTTP (GET/POST polling + manual
  requests), MQTT (broker, topics, QoS, subscribe/publish).
- mDNS/Bonjour discovery for ESP devices (e.g. esp32.local) and a manual IP
  entry fallback. Optional subnet scan for common ports.
- WiFi provisioning helper: instructions + UI to connect the phone to the
  ESP's access point (AP mode) and send WiFi credentials.
- Timeouts, retry, and clear error messages (wrong IP, no network, refused).

Done when: I can connect to an ESP32 over TCP, WebSocket and MQTT using
the test sketches you provide for each.
```

---

## PART 7: USB OTG Serial (Wired)

```
PART 7: USB serial transport implementing DeviceConnection.

- Detect USB devices on attach/detach, request USB permission, support common
  chips (CH340, CP210x, FTDI, native Arduino CDC).
- Configurable baud rate, data bits, parity, stop bits, DTR/RTS toggle
  (needed for Arduino auto-reset).
- Auto-open when a known device is plugged in (optional setting).
- Notes on required manifest intent-filters and device_filter.xml.

Done when: I can plug an Arduino Uno/Nano into the phone via OTG and exchange
serial data.
```

---

## PART 8: Protocol & Parsing Layer

```
PART 8: Data protocol layer between raw bytes and the app.

- Pluggable parsers: Line-based text (\n or \r\n), key:value ("dist:25.4"),
  CSV ("t,h,d"), JSON lines, and fixed-size binary packets (user-defined
  header/length/checksum).
- Command builders: plain text, templates with variables (e.g. "M{speed},{dir}\n"),
  JSON, binary frames with checksum.
- Per-project protocol settings stored in the project.
- A "parsed data" stream of named values (name, value, unit, timestamp) that the
  dashboard widgets will bind to.
- Unit tests for every parser, including malformed and partial data.

Done when: feeding the MockConnection different formats produces correct
named values in tests.
```

---

## PART 9: Dashboard Widget Engine

```
PART 9: Control and display widgets.

Build configurable dashboard widgets, each with a config model (freezed) and
renderer:
- Controls: Button (momentary and toggle), Switch, Slider, Joystick (2-axis,
  with dead zone and rate limiting), D-Pad, Text input/command box, Color
  picker, Dropdown/mode selector.
- Displays: Value label, Gauge, Progress bar, LED indicator, Chart (placeholder,
  full charts in Part 11), Log box.
- Each widget has: label, color, icon, size, position, send-command template
  (what's sent on press/release/change), and a data binding (which named value
  it shows).
- Press-and-hold behavior (sends repeatedly while held, and a stop command on
  release; critical for RC cars).
- Haptic feedback and optional sound.
- Rate limiting so fast slider/joystick moves don't flood the device.

Done when: a hardcoded sample dashboard works against the Mock connection and
shows live values.
```

---

## PART 10: Dashboard Layout Editor

```
PART 10: Edit mode for dashboards.

- Edit mode toggle: add a widget from a palette, drag to move, resize with
  handles, snap-to-grid, delete, duplicate, long-press to open settings.
- Widget settings sheet: all config fields from Part 9 with a live preview
  and command-template helper.
- Multiple pages/tabs per dashboard.
- Undo/redo, lock layout, save automatically to the project.
- Works in both orientations (separate layouts per orientation is optional).
- Edit existing buttons, create new ones, reset to template.

Done when: I can build a full custom controller from scratch, close the app,
reopen it, and the layout is exactly the same.
```

---

## PART 11: Data Visualization & Logging

```
PART 11: Sensor data monitoring (e.g., ultrasonic distance).

- Live line charts (fl_chart or better) with a rolling window, auto-scale,
  pause/resume, multiple series, and zoom/pan.
- Gauges, min/max/average stats, threshold alerts (vibration/notification).
- Data logging to the local database with sessions (start/stop), with
  downsampling for performance.
- Export a session as CSV/JSON and share it. View past sessions with charts.
- Per-project data-binding selection (which parsed values to plot).

Done when: an ultrasonic sensor sketch (provide it) streams distance and I see
a smooth live chart, can log it, and can export the CSV.
```

---

## PART 12: Serial Terminal / Console

```
PART 12: Terminal screen.

- Scrollable, performant console showing RX/TX with timestamps and colors.
- Send box with history, line-ending options (None/NL/CR/CR+NL), ASCII/HEX mode.
- Filter/search, auto-scroll toggle, clear, copy, save log to file.
- Quick-command chips saved per project.
- Handles high-throughput data without freezing the UI (buffering/batching).

Done when: it behaves like a good Arduino Serial Monitor over every transport.
```

---

## PART 13: Phone Camera Streaming

```
PART 13: Share the phone camera with ESP/Arduino projects.

- Camera preview using the camera package (or CameraX via platform channel if
  better for streaming).
- Stream modes: (a) the phone hosts an MJPEG HTTP server so other devices can
  pull frames from http://<phone-ip>:port/stream, (b) push frames to a device
  over WebSocket/TCP/HTTP POST, (c) snapshot on command.
- Adjustable settings: resolution presets (QVGA 320x240, VGA 640x480, 720p,
  1080p), custom size, FPS, JPEG quality, front/back camera, grayscale,
  rotation, flip, and an optional lower-bandwidth mode.
- Resizing and compression must run off the UI thread (isolate or native).
- Foreground service with notification so streaming continues in the
  background, plus the Android 17 camera/foreground-service permission rules.
- Show live stats: FPS, bitrate, connected clients.
- Provide an ESP32 test sketch that reads the stream and also an example
  Python/OpenCV client.

Done when: my ESP32 (or a PC on the same WiFi) can receive the phone's camera
stream and I can change resolution live.
```

---

## PART 14: Templates (RC Car, Drone, Sensor Monitor, More)

```
PART 14: Ready-made project templates.

Create templates that pre-build a dashboard, protocol and sample sketch:
1. RC Car (joystick/D-pad, speed slider, lights, horn, distance display)
2. Drone (throttle/yaw/pitch/roll sticks, arm/disarm with safety confirm,
   battery/altitude/attitude displays, a failsafe note)
3. Ultrasonic/Environmental Sensor Monitor (charts, gauges, logging)
4. LED/Relay Home Controller (switches, schedules)
5. Robot Arm (sliders per servo, saved poses)
6. Camera Robot (camera stream + drive controls)

- Template picker UI when creating a project.
- Each template includes a matching Arduino/ESP32 sketch stored in the Code
  Library and a wiring/pinout note.

Done when: choosing a template gives a working dashboard that matches its
sketch.
```

---

## PART 15: Phone Sensors as Inputs

```
PART 15: Use the phone itself as an input/output.

- Accelerometer/gyroscope tilt-steering (calibration, dead zone, sensitivity,
  invert axes), GPS location sent to the project, microphone level, voice
  commands (speech-to-text mapped to commands), flashlight, vibration.
- A new dashboard widget "Phone Sensor" that maps a phone sensor to a command
  template.
- Battery-friendly: start sensors only when the widget is visible.

Done when: I can steer an RC car by tilting my phone.
```

---

## PART 16: Code Library

```
PART 16: Arduino/ESP code manager.

- Store sketches (.ino/.cpp/.h) with title, board, tags, notes, and link to a
  project.
- Import from file, paste, or share intent; export/share; copy to clipboard.
- Syntax-highlighted viewer/editor (C++).
- Auto-generate a starter sketch for a project from its dashboard (buttons
  → serial command handlers, sensors → print statements) for the selected
  transport (BT serial, WebSocket, etc.).
- Wiring notes and library list per sketch.

Done when: I can generate a sketch from my dashboard and copy it into the
Arduino IDE.
```

---

## PART 17: Settings, Background Service & Safety

```
PART 17: Reliability and safety.

- Settings: theme, language, default baud rate, auto-reconnect, haptics,
  keep-screen-on, data/log retention, unit preferences, backup/restore all
  data.
- Foreground service to keep connections alive in the background with a
  notification (disconnect action).
- Safety features: emergency STOP button always visible on control
  dashboards, configurable "stop command on disconnect/app pause", heartbeat
  packets so firmware can detect lost connection, confirmation for dangerous
  actions (arming a drone).
- Crash-safe handling and optional anonymous logging toggle (off by default).

Done when: backgrounding the app keeps the connection alive, and the STOP
and failsafe behavior work.
```

---

## PART 18: Testing, Performance & Release

```
PART 18: Hardening.

- Unit tests (parsers, repositories, connection manager), widget tests (key
  screens), and an integration test using the MockConnection.
- Profile and fix performance: jank on dashboards, memory leaks on streams,
  battery use in streaming.
- Accessibility (touch target sizes, contrast), localization setup.
- Error reporting, onboarding tutorial, and an in-app help section.
- Release: app icon, splash, ProGuard/R8 rules, signing config, build the
  release APK/AAB, and a Play Store checklist.

Done when: the release build runs smoothly on a real Android 17 device and
all tests pass.
```

---

## Tips for best results

- If the AI's answer is cut off, say: "Continue from the last file, don't repeat earlier ones."
- If something breaks, paste the **full error** and the file, and say "Fix only this."
- Commit to Git after each part so you can roll back.
- Test with the Mock connection first, then real hardware.
- Add extra features later as new parts (OTA firmware updates, voice assistant, AI-based gesture control, cloud sync).