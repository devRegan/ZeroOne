# ZeroOne Complete Product and UX Design

**Status:** Approved design direction  
**Product:** ZeroOne Android application  
**Audience:** Makers, students, educators, hobbyists, and hardware developers  
**Document scope:** Visual design, information architecture, interaction, responsive layout, accessibility, safety, content, and implementation acceptance  
**Authoritative requirements:** [PROJECT_ZeroOne.md](./PROJECT_ZeroOne.md)  
**Implementation record:** [PROJECT_DETAILS.md](./PROJECT_DETAILS.md)  
**Release guidance:** [PROJECT_PRODUCTION.md](./PROJECT_PRODUCTION.md)

> This document defines the intended user experience. It does not claim that every
> design target is implemented. Where software and physical hardware status differ,
> the interface must use the evidence labels and limitations described in
> Section 15.

---

## 1. Product promise

ZeroOne is a calm, practical workspace for building, connecting, controlling,
and understanding hardware projects.

The interface must make four things immediately clear:

1. **What is open:** the current project and page.
2. **What is reachable:** connected, disconnected, scanning, or failed.
3. **What can be done now:** the next useful action.
4. **What is safe:** especially STOP, disconnect, reconnect, and potentially
   hazardous controls.

### Experience principles

- **Project-first:** board details, connection, dashboard, tools, and code stay
  together.
- **Task-first:** show the user's current goal; hide advanced configuration until
  it is needed.
- **Status before decoration:** every live or networked activity has explicit text,
  iconography, and controls.
- **Predictable action placement:** primary actions stay in consistent locations.
- **Safe by default:** no live or critical action is hidden behind another control.
- **Evidence-based wording:** mock, simulated, software-tested, and physically
  verified features are never presented as equally proven.
- **Accessible by construction:** contrast, focus, text scale, touch targets, and
  non-color state cues are baseline requirements.
- **One layout system:** responsive rules replace one-off screen layouts.

---

## 2. Primary users and core journeys

| User | Primary goal | Most important screen | Protected need |
|---|---|---|---|
| Beginner maker | Create a project and connect safely | Project list and dashboard | Plain language, templates, STOP, warnings |
| Student | Learn sensors and protocol behavior | Sensor Monitor and Terminal | Clear units, demo data, copy/export |
| Hobby controller | Operate a robot or vehicle | Project dashboard | Immediate STOP and no accidental sends |
| Developer | Debug bytes and transport behavior | Terminal and Code Library | Search, raw/Human-readable views, logs |
| Educator | Reuse and distribute examples | Templates and project import/export | Template limits, source notes, pinout |

### Core journeys

1. **Start:** open the app → choose or create a project → review template →
   configure connection → open dashboard.
2. **Reconnect:** open project → view connection state → use profile or discovery →
   connect → confirm success.
3. **Operate:** open dashboard → read status → enter control mode → operate →
   STOP/disconnect when finished.
4. **Debug:** open Terminal or Sensor Monitor → select a series/profile → observe →
   filter/log/export or copy.
5. **Share code:** open Code Library or Generate Arduino Sketch → review generated
   placeholders → copy/export/import.
6. **Recover:** encounter denial/error/stale data → read inline recovery steps →
   retry, edit, or open Android settings.

---

## 3. Information architecture

### 3.1 Global destinations

The five top-level destinations remain:

- **Projects** — create, browse, search, sort, import, duplicate, edit, export.
- **Connect** — project connection profiles, discovery, provisioning, diagnostics.
- **Camera** — preview and trusted-network image sharing.
- **Code** — reusable or project-linked Arduino/C++ source.
- **Settings** — appearance, preferences, permissions, data, help, privacy, safety.

Sensor Monitor, Terminal, dashboard editing, and project editing are
**project-scoped** destinations. The app bar must show the active project name
and provide Back to the project dashboard.

### 3.2 Recommended hierarchy

```text
Projects
├── Project list
├── New project / template
├── Import project
└── Project dashboard
    ├── Run controls
    ├── Dashboard editor
    ├── Sensor Monitor
    ├── Terminal
    └── Generated / linked Arduino code

Connect
├── Saved project profiles
├── Bluetooth / BLE picker
├── Wi-Fi transport picker
├── USB serial picker
├── Wi-Fi provisioning
└── Permission and retry guides

Camera
├── Live preview
├── Snapshot
└── Sharing configuration

Code
├── Library search
├── Source editor
└── Import / share / export

Settings
├── Appearance and language
├── Connection behavior
├── Display and feedback
├── Data and storage
├── Safety
├── Permissions
└── About / Help / Privacy
```

### 3.3 Navigation rules

- Compact width: bottom `NavigationBar`.
- Width 600–839 dp: navigation rail is allowed when content remains readable.
- Width 840 dp and above: use a navigation rail and a centered content column
  with a maximum width of 1120 dp.
- Never add a drawer alongside bottom navigation or a rail.
- Preserve scroll position, search, sort, active project, and unsaved form drafts
  when navigation state allows.
- Unsaved source, project, layout, or protocol edits require a Back/leave warning.
- Nested routes use Back; primary destinations use navigation selection.
- Back from a project tool returns to that project dashboard, not the project list.

---

## 4. Global visual system

### 4.1 Material foundation

Use Material 3, current theme roles, and the existing teal accent as a brand cue.
Do not duplicate theme colors as hard-coded hex values in feature widgets.

| Role | Usage |
|---|---|
| `primary` / `onPrimary` | Primary actions and selected controls |
| `secondaryContainer` | Quiet selected or supporting surfaces |
| `surface` / `surfaceContainerLow` | Page and grouped surfaces |
| `surfaceContainerHigh` | Elevated dialogs and menus |
| `outlineVariant` | Low-emphasis borders and dividers |
| `error` / `onError` | STOP, failed, destructive, rejected |
| `tertiary` | Informational or maker accents only |

### 4.2 Semantic state colors

Semantic meaning must also be written:

| State | Required cue |
|---|---|
| Connected | Connected + link icon |
| Connecting/Reconnecting | Progress + “Connecting…” |
| Disconnected | Disconnected + link-off icon |
| Success | Completed wording and success icon |
| Warning | Amber/attention state + explanation |
| Error | Error/red state + recovery action |
| Demo/Mock | Explicit “Mock” or “Simulation” badge |
| Stale data | Timestamp + “Stale” label |
| Paused | Pause icon + “Paused” |

Do not use success green, warning amber, or error red for decorative purposes.

### 4.3 Typography

- Screen title: `headlineSmall`
- Screen/section title: `titleLarge`
- Card and grouped title: `titleMedium`
- Body and control text: `bodyLarge`
- Supporting text and metadata: `bodyMedium` / `bodySmall`
- Labels and compact badges: `labelMedium`
- Code, protocol data, addresses, and hex: monospace

Use sentence case. Labels should describe an action or state, not a noun when
pressed. Example:

- Preferred: **Create project**, **Start stream**, **Save layout**
- Avoid: **Submit**, **Go**, **OK**, **Start** with no context

Allow text to wrap. Never hide an essential label to preserve a compact layout.

### 4.4 Spacing, corners, and elevation

Use a 4 dp base scale: 4, 8, 12, 16, 24, 32, 40, 48.

| Element | Recommended radius |
|---|---|
| Small icon control | 8 dp |
| Text field, compact button | 12 dp |
| Standard button / chip | 12–16 dp |
| Card and section panel | 16–20 dp |
| Sheet and dialog | 20–28 dp |

Use tonal surfaces or 1 dp outline borders instead of large shadows. Elevation is
reserved for floating actions, menus, dialogs, and sheets.

Page gutters:

- Compact: 16 dp
- Regular and tablet: 24 dp
- Wide: 32 dp

---

## 5. Responsive layout and global shell

### 5.1 Breakpoints

| Width | Layout |
|---|---|
| `<600 dp` | Bottom navigation, single column |
| `600–839 dp` | Bottom navigation or rail depending on task; use 1–2 columns |
| `>=840 dp` | Rail, centered content, adaptive dashboard grid |

Breakpoints are based on available width, not a stored phone/tablet category.
In landscape, prioritize controls and charts over long prose. Short-height screens
must keep STOP and primary status visible.

### 5.2 App shell

```text
+------------------------------------------------------+
| Back / project name                 Secondary action |
|------------------------------------------------------|
|                                                      |
|  [Status / context]                                  |
|  [Scrollable task content]                           |
|                                                      |
|                                      [STOP / FAB]    |
|======================================================|
| Projects | Connect | Camera | Code | Settings        |
+------------------------------------------------------+
```

For wide layouts, replace the bottom bar with a rail and leave content centered.
Do not duplicate global navigation in an app bar menu.

### 5.3 Safe areas and keyboard

- Respect system gesture and notch areas.
- Avoid fixed viewport-height layouts for forms.
- Forms and dialogs must scroll above the open keyboard.
- Snackbar, sheets, and floating controls must not cover Save, Send, or STOP.
- Dashboard controls use the safe area and reachability of the user's thumbs.
- Use `ScaffoldMessenger` feedback for brief results and inline content for
  persistent errors.

### 5.4 Global action hierarchy

Each screen has at most one main filled action:

- Projects: **New project**
- Project form: **Create project** or **Save changes**
- Dashboard run mode: **STOP** when hardware is active
- Dashboard edit mode: **Finish editing**
- Connections: **Connect** for the target profile
- Camera: **Start sharing** or **Stop sharing**
- Sensor Monitor: **Start/Stop logging**
- Terminal: **Send**
- Code: **Save**

Secondary actions use outline, tonal, icon, or text buttons and overflow menus.

---

## 6. Shared components

### 6.1 Screen header

The header contains:

- Concise screen title.
- Optional Back button for nested routes.
- One or two relevant actions.
- Overflow menu for destructive or low-frequency actions.

Project-scoped tools show both project name and tool name:

```text
RC Car
Sensor Monitor
```

### 6.2 Cards

Cards group meaningful, independent information. Do not nest cards by default.
Use:

- AppCard: persisted project, connection profile, setting group, or summary.
- StatusCard: connection/camera/logging state.
- SectionHeader: title plus optional action and supporting subtitle.
- EmptyState: one purpose and one direct recovery action.
- ErrorState: reason, safe next step, and retry only where retry is valid.
- LoadingState: operation and optional progress.

### 6.3 Status chips

Status chips include icon and text. Live status must never be communicated only
through a filled dot or pulsing animation.

### 6.4 Buttons

Minimum target: 48 × 48 dp.

| Type | Use |
|---|---|
| FilledButton | One primary action |
| FilledTonalButton | Important alternate action |
| OutlinedButton | Secondary, reversible action |
| TextButton | Low-emphasis action |
| IconButton | One familiar icon with tooltip and semantic label |
| FAB / extended FAB | Continuous access only, such as STOP |

Buttons must show a local busy state and prevent duplicate submissions.
If an action is unavailable, keep it visible only when the reason can be explained;
otherwise remove or replace it with a valid next action.

### 6.5 Fields and validation

- Label above or in the field.
- Required status is explicit.
- Helper text appears before entry and remains close to the field.
- Validation appears inline under the failed field.
- Entered values survive validation failures.
- Advanced fields are progressively disclosed.
- Numeric fields show range and unit.
- Protocol/command editors include a preview of exact output.

Dialogs are for short decisions. Full-screen or sectioned forms are preferred for
project and advanced configuration flows.

### 6.6 Empty, loading, and error states

Each screen documents four states:

| State | Behavior |
|---|---|
| Loading | Skeleton or local spinner; identify what is loading |
| Empty | Explain why and give one relevant action |
| Error | Explain impact and safe recovery |
| Success | Confirm only after completion and show resulting state |

Never use a success snackbar for queued, not-yet-delivered commands.

---

## 7. Screen specifications

### 7.1 Projects

**Purpose:** find or start hardware work quickly.

The title area shows project count, New Project, Import, and search/sort.
Project cards show:

- Name
- Board type
- Short description
- Update status
- Connection or Mock indicator
- Overflow menu

Overflow actions: Edit, Duplicate, Export, Delete. Deletion uses a snackbar
undo where data can be restored. A persistent confirmation is required only for
irreversible deletion or when undo is unavailable.

Separate empty states:

- No projects: create or import.
- No search matches: clear search or change sort.
- Import failure: keep file, show a specific validation or migration message,
  and offer retry.

### 7.2 New or edit project

Use progressive sections:

1. Identity: name, description, icon, notes.
2. Board/template: board, template preview, kit dependencies.
3. Connection: profile, transport, address, serial settings.
4. Protocol: incoming format and command format.
5. Review and save.

Sticky or bottom actions remain reachable on long forms:

- **Create project**
- **Save changes**
- **Cancel**

Template preview must list:

- Board
- Dashboard controls
- Starter sketch and source filename
- Pinout/wiring assumptions
- Required libraries
- Required permissions
- Network credentials or time service requirements
- Safety warnings
- Verification status

Template defaults may be changed before saving. Never present a template sketch
as physically verified.

### 7.3 Project dashboard

The dashboard answers:

- Which project is open.
- Connection status and transport.
- Active page.
- Next safe action.

The header can contain Edit, Sensor Monitor, Terminal, Generate Sketch, and
overflow actions. Use a two-tier layout on wide screens:

- Persistent project/connection header.
- Control grid.
- Compact status and tool links.

One STOP FAB is fixed and visually dominant whenever control is active. It must
remain above page content and navigation. It sends only configured/app-level
failsafe commands and must not claim independent hardware safety.

Control behavior:

| Widget | Required feedback |
|---|---|
| Momentary button | Pressed state; stop/release command |
| Toggle | Exact current state and requested state |
| Slider | Value and unit; live or commit behavior |
| Joystick/D-pad | Active direction and neutral state |
| Text/number | Preview and send state |
| Dropdown | Selected option and send state |
| Color | Selected color and send state |
| Value/gauge/progress/LED | Source, value, unit, timestamp |
| Chart | Live/stale/paused state and source |

Continuous controls must send neutral/stop on release, route change, app pause,
app hide, and widget removal when configured.

### 7.4 Dashboard editor

The editor is visually distinct from Run mode. It has:

- Page selector
- Add Widget
- Undo/Redo
- Lock/Unlock
- Settings
- Finish Editing
- Save/Discard unsaved state

Drag and resize are optional convenience. The widget settings sheet must provide
accessible alternatives for size, position, binding, command, and deletion.
Moving or resizing must show occupied grid/state.

The existing implementation uses one dashboard layout across portrait and
landscape. The UI must not imply separate layout customization.

### 7.5 Connections

Connections are organized by project and transport:

- Mock
- BLE
- Bluetooth Classic
- Wi-Fi
- USB serial

Each profile card shows project, transport, destination, state, and one
Connect/Disconnect action.

Discovery states:

- Explain what is being scanned.
- Show progress and stop/retry.
- Separate saved devices from new results.
- Show a useful name and meaningful transport details.
- Never expose raw identifiers unless advanced details are requested.
- Manual address entry remains available.

Transport details include:

- BLE: device, service, write and notify characteristic.
- Classic: paired device, SPP UUID.
- Wi-Fi: TCP/UDP/WebSocket/HTTP/MQTT, host, port, topics, timeout.
- USB: VID/PID/device, baud, data, parity, stop, DTR/RTS.
- Mock: clearly labeled development/demo.

Permission reasons appear immediately before the operating-system prompt.
After denial, explain reduced behavior and offer Retry or Android Settings.

Provisioning must show:

- Selected ESP/AP network.
- Steps and expected phone network.
- Progress.
- Success and recovery.
- Local credentials remain confidential and are not included in ordinary export.

### 7.6 Camera

Preview occupies the largest visual area. Controls are grouped:

- Start/Stop sharing
- Snapshot
- Sharing mode
- Destination
- Resolution/FPS/quality
- Camera, rotation, flip, grayscale

Before Start sharing, show:

- Selected mode
- Destination
- Local-network exposure
- Foreground/notification requirement

While sharing:

- Show an immediate Stop action.
- Show server address or destination.
- Show sharing state and local client count/FPS/bitrate.
- Show that MJPEG HTTP sharing is unauthenticated and local-network-only.
- Keep foreground service state visible.

The preview, snapshot, and live sharing states must be distinct.

### 7.7 Sensor Monitor

Prioritize chart readability and live values:

- Project name
- Selected series and units
- Live/stale/paused state
- Toolbar for pause and logging
- Statistics: current, minimum, maximum, average
- Threshold controls
- Session history/export

No-sample, paused, stale, and threshold-crossed states are explicit. Chart colors
must remain distinguishable and supported by series labels.

Logging UI shows Start/Stop and active session clearly. CSV/JSON export uses
Android sharing and must identify the project/session.

Saved-session mode keeps the selected series and unit visible and disables
expectations of live updates.

### 7.8 Terminal

The terminal is a focused technical workspace:

- Timestamped RX/TX stream
- RX/TX distinction by label and icon, not only color
- ASCII/HEX view
- Search and RX/TX filter
- Auto-scroll state
- Clear, copy, save
- Send field and Send action
- Line ending
- Recent and saved quick commands

Keep send controls together and preserve stream visibility with the keyboard open.
Incoming output is bounded and batched. Search, copy, and save must retain
timestamps and direction.

### 7.9 Code Library

Code cards show title, filename, board, project, tags, and source status.

In the editor:

- Editable source and metadata are separated.
- Save, Copy, Export/Share, and Import are discoverable.
- C++ source uses monospace typography and syntax colors with both-theme contrast.
- Unsaved source changes require leave confirmation.
- Android share input is reviewed before saving.
- Generated code clearly identifies TODOs and hardware-specific placeholders.

### 7.10 Settings

Group settings by intent:

1. Appearance and language
2. Connection behavior
3. Display and feedback
4. Data and storage
5. Safety
6. Permissions
7. Help and privacy

Important copy must explain:

- Theme and language
- Default serial baud
- Haptics
- Keep screen on
- Log retention
- Auto-reconnect/backoff
- Heartbeat
- STOP on pause/hide/disconnect
- App backup and credential exclusions
- Restore overwrite behavior
- Camera/network sharing exposure
- Independent watchdog requirements

---

## 8. Interaction patterns

### 8.1 Press and hold

Emergency STOP: press once; no hold, confirmation, or animation delay.
Momentary controls: send active command on press and stop/release command on
release. Avoid long gesture-only behavior.

### 8.2 Confirmation

Confirm:

- Irreversible project/source deletion
- Credential-bearing export
- Drone arm/disarm or similarly hazardous state
- Restore that overwrites data
- Commands that can energize or move actuators

Do not confirm routine navigation, pause/resume, theme changes, or safe undo.

### 8.3 Undo

Use snackbar undo for reversible project deletion and layout/source operations
that have a reliable snapshot. Undo should remain visible for enough time and
not be the only way to recover because of accessibility.

### 8.4 Progress

Show progress inside the action or affected card. Prevent repeated connect,
send, save, start, or delete requests. Restore a valid label or state after
completion or failure.

### 8.5 Motion

- Small feedback: 120–200 ms.
- Surface/navigation transition: 180–250 ms.
- No high-frequency sensor/chart animation.
- Respect reduced-motion settings.
- Never animate a safety-critical action before it executes.

---

## 9. Content and terminology

Use consistent terms:

| Term | Meaning |
|---|---|
| Project | Board/dashboard/connection/code bundle |
| Connection profile | Saved transport settings for a project |
| Dashboard | The user's live control layout |
| Sensor Monitor | Rolling chart and logged session tool |
| Terminal | Raw RX/TX debug tool |
| Mock | Development/demo transport |
| Sharing | User-started phone camera publishing |
| STOP | App-level configured failsafe command |

Avoid unexplained terms such as “MTU,” “SPP,” “QoS,” “DTR/RTS,” or “mDNS” in
primary labels. If advanced terms are needed, put one-line definitions or examples
near the field.

Use locale-aware number, date, unit, and plural formatting. Retain English ARB
resources and avoid concatenated or hard-to-translate strings.

---

## 10. Accessibility

### 10.1 Required behavior

- Minimum 48 × 48 dp touch targets.
- WCAG AA text and essential control contrast in light and dark themes.
- Visible keyboard focus.
- Logical reading and focus order.
- Meaningful semantic names for every icon and control.
- Numeric ranges, units, and selected values announced.
- Status changes announced once, not on every sensor sample.
- Charts include a textual summary or data alternative.
- Terminal and code support selection/copy.
- Dashboard editor has non-drag alternatives.
- No gesture-only primary action.
- Large text and 200% display scaling must not clip controls.
- Reduced motion must disable decorative transitions.

### 10.2 Assistive feedback

Announce:

- Connection state transitions.
- Camera sharing start/stop.
- Logging start/stop.
- Threshold crossing.
- Permission denial and retry availability.
- Save success/failure.
- STOP sent or failsafe send failure.

Do not announce each chart point or terminal chunk.

---

## 11. Safety and reliability

Every hardware-facing feature must follow this model:

1. Identify the selected project and transport.
2. Show whether data is live, stale, paused, or disconnected.
3. Confirm the exact action and target before sending.
4. Show the request as queued/sent only when the app knows that state.
5. Preserve independent firmware failsafes.
6. Provide Stop/Disconnect immediately.

Required safety copy:

> “STOP sends the app's configured stop commands. It cannot guarantee that
> hardware will stop. Use an independent firmware watchdog and safe wiring.”

Additional rules:

- STOP is never hidden, disabled for normal operation, or replaced by navigation.
- Disconnect, app pause, route change, and app hide may send stop commands.
- Unconfigured commands are not inferred or guessed.
- Voice/listening is user-started and only configured phrases can send commands.
- Drone controls require clear confirmation for arming.
- Relay and motor outputs must show their wiring and power warnings.
- Camera sharing is explicitly local-network and unauthenticated.
- App backups exclude secure credentials unless a future explicit credential export
  flow is added and clearly warned.

---

## 12. Evidence and verification labels

Where verification is unclear, the UI must use one of these labels:

| Label | Allowed meaning |
|---|---|
| Mock / Demo | Software-only or simulated behavior |
| Software tested | Automated or local software check passed |
| Physically verified | Named hardware/device test passed |
| Requires setup | Hardware-independent TODO or credential/pin setup remains |

Never infer physical support from a successful Mock or loopback test.

Known design exceptions that must remain visible:

- The dashboard chart is a placeholder; use Sensor Monitor for full live/logging
  chart behavior.
- Dedicated key/value, CSV, JSON, and binary mapping editors are incomplete.
- Generated sketches contain hardware TODOs and pin/action placeholders.
- Drone mode is telemetry/control demonstration only, not a flight controller.
- Camera MJPEG HTTP sharing has no authentication.
- Secure app backup/restore behavior must exclude credentials unless explicitly
  designed and reviewed later.

---

## 13. Design tokens and implementation notes

Reuse existing shared widgets where practical:

- [app_theme.dart](../lib/core/theme/app_theme.dart)
- [maker_hub_scaffold.dart](../lib/core/widgets/maker_hub_scaffold.dart)
- [app_bottom_navigation_bar.dart](../lib/core/navigation/app_bottom_navigation_bar.dart)
- [app_card.dart](../lib/core/widgets/app_card.dart)
- [primary_button.dart](../lib/core/widgets/primary_button.dart)
- [status_chip.dart](../lib/core/widgets/status_chip.dart)
- [section_header.dart](../lib/core/widgets/section_header.dart)
- [empty_state.dart](../lib/core/widgets/empty_state.dart)
- [error_state.dart](../lib/core/widgets/error_state.dart)
- [loading_state.dart](../lib/core/widgets/loading_state.dart)

Implementation rules:

- All feature UI consumes theme roles and text scale.
- Navigation and routes remain project-aware.
- Each feature owns loading, empty, error, and success states.
- Shared layout behavior belongs in core widgets, not feature files.
- High-frequency streams update local controls/chart data, not the entire screen
  on every sample.
- Transport, protocol, and hardware behavior remain behind domain interfaces.
- Generated UI text comes from ARB resources where translations will vary.

---

## 14. Implementation sequence

1. Consolidate theme roles, typography, spacing, radii, and shared states.
2. Replace/balance the shared scaffold and add responsive rail behavior.
3. Complete Projects → Create/Edit → Dashboard → Connections.
4. Improve dashboard run/edit modes and enforce STOP/disconnect placement.
5. Align Sensor Monitor, Terminal, Camera, and sharing states.
6. Align Code Library, Settings, onboarding, help, permissions, and dialogs.
7. Add protocol mapping and command preview editors only after core flows are stable.
8. Complete accessibility and large-text verification.
9. Complete real-device, release, privacy, and store testing.

Before each screen is complete:

- Compare light and dark themes.
- Test compact, regular, tablet, portrait, and landscape widths.
- Test 200% text scale and open keyboard.
- Test loading, empty, no-match, error, success, stale, denied, and offline states.
- Test lifecycle pause/resume and route changes.
- Test TalkBack, keyboard focus, and copy/share flows.

---

## 15. Acceptance checklist

### Navigation and hierarchy

- [ ] Every screen has an identifiable title and current project/context.
- [ ] Bottom navigation appears below 600 dp.
- [ ] Rail navigation is used when width and task demand it.
- [ ] Nested tools return to the correct project dashboard.
- [ ] Unsaved edits are preserved or confirmed before discard.

### Visual system

- [ ] Typography, spacing, cards, fields, and action hierarchy are consistent.
- [ ] Light and dark themes pass essential contrast checks.
- [ ] Focus, selected, disabled, pressed, and busy states are visible.
- [ ] No essential text is clipped or forced into horizontal overflow.
- [ ] Cards are not nested or used purely for decoration.

### Projects and dashboard

- [ ] Project search, sorting, create, edit, import, export, duplicate, and delete work.
- [ ] Empty and no-match states differ and offer the right action.
- [ ] Dashboard clearly shows project, transport, and connection state.
- [ ] Run and Edit modes are visually distinct.
- [ ] STOP remains visible and sends app-level failsafe commands immediately.
- [ ] Continuous controls stop on release and lifecycle inactivity.
- [ ] Widget settings offer accessible alternatives to drag/resize.

### Connections

- [ ] Saved profile, transport, destination, and state are visible.
- [ ] Connect/Disconnect/Retry states are explicit and repeat-safe.
- [ ] Discovery explains scanning, permissions, stop, and recovery.
- [ ] Mock is never presented as physical hardware support.
- [ ] Wi-Fi and USB permission requirements are clear and contextual.

### Sensor, Terminal, and Camera

- [ ] Sensor live/stale/paused/no-sample states are explicit.
- [ ] Session logging, history, and export are discoverable.
- [ ] Terminal RX/TX, ASCII/HEX, send, and filters remain usable.
- [ ] Camera preview is primary and sharing controls are explicit.
- [ ] Sharing destination and unauthenticated local-network exposure are shown.

### Code and Settings

- [ ] Code metadata, source, and generated TODOs are understandable.
- [ ] Unsaved code changes warn before leaving.
- [ ] Settings are grouped by intent and consequences are explained.
- [ ] Credential export/backup behavior is accurate and warned.
- [ ] Help covers supported flows and hardware verification limits.

### Accessibility and safety

- [ ] All primary and icon actions meet touch-target and semantic-label requirements.
- [ ] Screen readers receive meaningful state changes, not every data sample.
- [ ] Text scaling and keyboard-open layouts remain usable.
- [ ] Motion has reduced-motion support.
- [ ] STOP copy does not overpromise hardware safety.
- [ ] Risky and destructive actions are confirmed appropriately.

### Verification

- [ ] Narrow and wide layouts pass focused widget tests.
- [ ] Loading, empty, error, stale, denied, and disconnected states are tested.
- [ ] Light/dark and 200% text scale are checked on representative devices.
- [ ] Mock/software-tested/physically verified claims match tested evidence.
- [ ] Automated tests pass and release verification is separately documented.

---

## Related project references

- [Project specification](./PROJECT_ZeroOne.md)
- [Implementation and acceptance record](./PROJECT_DETAILS.md)
- [Production and device testing guide](./PROJECT_PRODUCTION.md)
