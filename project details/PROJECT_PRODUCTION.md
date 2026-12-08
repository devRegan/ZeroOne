# ZeroOne Production and Google Play Release Guide

**Prepared:** 2026-12-08  
**Project:** ZeroOne Flutter app  
**Android application ID:** `com.zeroone.makerhub`

This is the practical release checklist for taking the current project to a
production-quality Android app and publishing it on Google Play. It supplements
the feature and acceptance record in
[`PROJECT_DETAILS.md`](./PROJECT_DETAILS.md). Google Play policies and
submission screens change; recheck the linked official documentation and
Play Console requirements immediately before submission.

## Current release snapshot

| Area | Current project state |
|---|---|
| Android application ID | `com.zeroone.makerhub`; treat as permanent after publishing |
| Android minimum SDK | 26 (Android 8.0) |
| Compile and target SDK | 37 |
| Play target API policy | As of 2026-12-08, new apps and updates must target API 36 or higher; this project targets 37 |
| App version | `1.0.0+1` in `pubspec.yaml` |
| Release shrinking | R8 and resource shrinking are enabled |
| Signing | `android/app/build.gradle.kts` uses the debug signing key if `android/key.properties` is absent |
| Launcher icon input | `assets/ZeroOneMasterIcon_124x124px.png`; prepare a separate store-quality 512x512 listing icon |
| Verification | Flutter analysis, automated tests, and Android/web builds have passed; see the latest session results and `PROJECT_DETAILS.md` |
| Remaining acceptance | Physical transport/device checks, representative performance testing, and the device integration-test runner still need closure |

**The current release output is not Play-ready until production upload signing
is configured.** A release build can succeed while being signed with the local
debug key. Do not upload that artifact.

## Release gates

Do not submit to production until all of these are true:

- The release is signed with a dedicated upload key and enrolled in Play App
  Signing.
- The production AAB has been installed and exercised through a Play testing
  track, including its minified release build.
- Every advertised hardware feature has been verified on representative
  physical hardware, or is clearly identified as a demo/unsupported feature.
- Privacy, permission, foreground-service, and Data safety declarations match
  the behavior of this exact release and its third-party libraries.
- The privacy policy, support contact, store listing, screenshots, and content
  rating are complete.
- The applicable Play testing requirements have been completed.

## 1. Finalize the app before release

### Confirm scope and product claims

Use `PROJECT_DETAILS.md` to turn each remaining item into a pass/fail
acceptance task. At minimum:

- Verify BLE, Bluetooth Classic/SPP, Wi-Fi transports, mDNS/manual address,
  USB-OTG serial, and the terminal on the intended boards and Android phone.
- Verify sensor readings, sensor-session history/export, and project
  backup/restore. Confirm that secure credentials stay excluded from exported
  backups.
- Verify camera preview and each advertised sharing mode with a real client.
  Confirm camera and connected-device foreground notifications, background
  behavior, stop behavior, and cleanup when the user ends a stream.
- Verify Android 13+ notification permission behavior, newer Android local
  network permission behavior, Bluetooth permissions, location, microphone,
  and USB device permission only when their features are used.
- Verify that the app's STOP action and transport disconnect behavior are
  clearly described as best-effort. Hardware firmware must implement its own
  watchdog and safe outputs.
- Keep the Drone template described as a telemetry/control demonstration, not
  a flight controller. Do not claim safe flight capability.
- The phone's MJPEG server currently has no authentication. Before launch,
  ensure users explicitly start it, understand that devices on the trusted
  local network may access it, and can stop it reliably. Decide whether this
  security model is acceptable for the intended audience.

Do not present a mock or unverified transport as physically supported. If a
feature cannot be accepted in time, remove it from the store claims or label
its limitations clearly in the app.

### Stabilize dependencies and generated output

- Use a supported stable Flutter/Dart toolchain and record the versions used
  for the release.
- Review dependency updates for Android 17/API 37 behavior, privacy practices,
  maintenance status, native libraries, and license requirements.
- Replace unconstrained direct dependency versions such as `any` in
  `pubspec.yaml` with tested version constraints. Keep `pubspec.lock` committed
  for the application.
- Regenerate generated Dart sources only when their inputs/dependencies
  change; review generated changes and run the complete checks afterward.
- Check the final merged Android manifest and AAB contents, not only the
  source manifest. Verify all permissions, services, intent filters, hardware
  requirements, and SDK declarations are intentional. Bluetooth, camera, and
  USB hardware are currently marked optional; preserve that behavior unless
  product requirements change.
- Ensure app text, permission explanations, onboarding, privacy disclosures,
  and store listing are consistent. English is currently the only bundled
  translation.

## 2. Run the final quality and device test plan

Run these from the project root after the final code and dependency changes:

```bash
flutter pub get
flutter analyze
flutter test
flutter test integration_test/mock_connection_flow_test.dart -d <ANDROID_DEVICE_ID>
flutter build apk --release
```

Replace `<ANDROID_DEVICE_ID>` with the actual ID from `flutter devices`; do
not type the angle brackets. The Android integration test has not consistently
returned a result in this environment. Treat that test as **not passed** until
it completes successfully on a device or a documented test-harness issue is
resolved.

The APK is useful for direct device smoke tests, but Google Play submissions
should use an Android App Bundle (AAB), as described below.

### Device and release-build matrix

Test the actual release candidate, not only debug mode:

- Install the release build on the connected V2520A/Android 17 phone and at
  least one additional supported Android version/device if available.
- Test clean install, first launch/onboarding, upgrade from the previous
  version, app pause/resume, process restart, and low-storage/error states.
- Test portrait, landscape dashboard use, narrow screens, large text/accessibility
  settings, dark and light themes, TalkBack labels, and keyboard/input behavior.
- Test project create/edit/delete/restore, import/export, backups, settings,
  and database migration from the preceding production version.
- For each physical transport, verify connect, receive, send, disconnect,
  reconnect, permission denial/retry, and app pause/resume.
- Test safety-critical controls with actuators disconnected or safely
  restrained. Verify the firmware's independent watchdog and safe state; do
  not rely on the phone or network to stop hardware.
- Test camera load, foreground notification behavior, device heat, memory,
  battery, and frame smoothness for a representative extended session.
- Check the Google Play pre-launch report and fix crashes, ANRs, permission
  problems, compatibility warnings, and serious accessibility/layout problems.

Keep logs/screenshots free of real passwords, Wi-Fi credentials, device
secrets, and personal data.

## 3. Complete privacy and policy work

### Privacy policy and Data safety

No public privacy-policy URL is recorded in the project documentation. Before
publishing:

1. Write a privacy policy that accurately describes this release, host it at a
   stable public HTTPS URL, and link it from both the app (for example, Help or
   Settings) and Play Console.
2. Audit data handling in the app **and every included SDK/plugin**. The app
   uses local project/database storage, secure credential storage, sensor
   logging, camera/microphone/location-related features, Bluetooth and local
   network transports, file import/export/sharing, and Android services.
3. For each data category, determine whether it is collected, shared, stored,
   processed only on-device, sent to a user-selected device/service, or
   transmitted by a third-party SDK. Record purpose, retention, security, and
   user controls. Do not infer the Play Data safety answer solely from the
   absence of an app account or analytics backend.
4. Complete Play Console's Data safety form accurately. Apps on closed,
   open, or production tracks must complete it; internal-testing-only apps are
   exempt. Google requires the form and privacy-policy URL even when the
   truthful declaration is that no user data is collected or shared.
5. Recheck disclosures whenever dependencies, network destinations,
   diagnostics, or data flows change.

The project documentation states that diagnostic uploads are not implemented
and anonymous diagnostics are off by default. Confirm this in the shipping
build and review all dependency behavior before making a no-collection claim.
Also verify Android's OS-level backup/data-extraction behavior separately from
the app's own backup/export feature, especially for connection credentials.

### Permissions and foreground services

Review each permission in `android/app/src/main/AndroidManifest.xml` against a
user-visible feature and remove anything unnecessary. Request access just in
time with a clear explanation and a useful denial path. In particular:

- Explain camera use for preview and user-started image sharing.
- Explain microphone and speech-recognition behavior, including whether the
  operating-system recognizer may process audio outside the device.
- Explain location use for GPS input and any transport/discovery flow that
  requires it.
- Explain Bluetooth, nearby Wi-Fi/local network, USB device, and notification
  access in their relevant screens.
- For `CameraStreamingService` (`camera`) and
  `ConnectionForegroundService` (`connectedDevice`), complete the Play Console
  foreground-service declaration for each type. Describe its user-visible
  purpose, what happens if the work is deferred or interrupted, and provide a
  video showing the user initiating that feature in the app. Keep the
  manifest type, runtime behavior, declaration, and reviewer instructions
  consistent.
- Review the final merged manifest for permissions added by dependencies,
  including any advertising identifier, background access, or data collection
  that is not present in the source manifest.

Answer Play Console's ads, target audience, content rating, app access, and
other declarations truthfully. Do not select an audience or claim a feature
simply to bypass a review question.

### Upcoming policy changes for this app's target API

The app targets Android 17 (API 37) and declares both
`ACCESS_FINE_LOCATION` and `ACCESS_LOCAL_NETWORK`. Google Play has announced
additional restrictions for apps targeting API 37 or higher:

- **Effective 2027-01-27 — location:** One-time or infrequent location
  requests must use Android's Location button. To use
  `ACCESS_FINE_LOCATION`, submit a Play Console declaration explaining why
  coarse location or the Location button cannot provide the core feature.
  Audit the GPS phone-sensor flow and every plugin/transport that requests
  location, then remove any unnecessary fine-location access.
- **Effective 2027-08-25 — local network:** Apps may request
  `ACCESS_LOCAL_NETWORK` only when it is necessary for core functionality and
  device pickers (including `NsdManager`) are insufficient. Submit the Play
  Console declaration explaining the core use and why a picker cannot satisfy
  it. ZeroOne's direct TCP, UDP, WebSocket, HTTP, and MQTT connections to
  user-selected hardware may need to be justified against this rule; Play's
  approval is not guaranteed. Prepare an architecture fallback if the
  declaration is not accepted.

These are announced effective dates, not assumptions. Recheck the live policy
before submission and before each API-37-targeting update.

Play Console also requires foreground-service declarations for apps targeting
Android 14 or higher. For current instructions and video requirements, see
[Foreground service requirements](https://support.google.com/googleplay/android-developer/answer/13392821).

## 4. Create and protect the production upload key

Use Play App Signing: Google Play holds the app-signing key used for delivered
APK splits; the developer uses a separate upload key to authenticate uploaded
AABs. Keep at least two secure, encrypted backups of the upload keystore and
its recovery information outside the repository. Never send it in chat, email,
or source control.

Generate a dedicated RSA upload key on a secure machine. `keytool` prompts for
passwords; do not put real passwords in shell history:

```bash
keytool -genkeypair -v \
  -keystore /secure/path/zeroone-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias zeroone-upload
```

Create `android/key.properties` locally (it is ignored by the repository's
`android/.gitignore`). Use the actual absolute keystore path:

```properties
storePassword=REPLACE_WITH_UPLOAD_STORE_PASSWORD
keyPassword=REPLACE_WITH_UPLOAD_KEY_PASSWORD
keyAlias=zeroone-upload
storeFile=/secure/path/zeroone-upload.jks
```

Protect both files with restrictive filesystem permissions and verify neither
is staged or committed. If the upload key is lost or compromised, follow the
Play Console upload-key reset process; do not replace or lose the Play-managed
app-signing key.

Before building, confirm that all four properties are non-empty and that
`android/key.properties` points to the intended keystore. The current Gradle
configuration intentionally falls back to **debug signing** when this file
does not exist. A successful build alone does not prove that the artifact is
properly signed.

## 5. Version and build the Play artifact

The app's permanent application ID is `com.zeroone.makerhub`. Choose the final
store name, icon, and package identity before the first upload; changing the
application ID later creates a different Play app.

The current version is `1.0.0+1` in `pubspec.yaml`. Before every upload:

- Increase the build number/version code to a value never previously uploaded.
- Set a user-facing semantic version name, such as `1.0.0`, `1.0.1`, or
  `1.1.0`.
- Keep version metadata and release notes aligned with the actual changes.

After production signing is configured and all gates above pass:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
```

The expected artifact is:

```text
build/app/outputs/bundle/release/app-release.aab
```

Upload the AAB to Play Console; do not upload a debug APK as the production
release. Verify the AAB exists, has the expected version/application ID, and
is signed with the upload key. Keep the AAB, source revision, build logs,
version number, and matching de-obfuscation/native debug symbols together in
the release archive. If Dart obfuscation is enabled later, archive its
`--split-debug-info` files for every release.

Install and exercise the Play-signed/internal-track version. R8 and resource
shrinking are enabled already, so this is necessary to catch release-only
problems that debug testing will miss.

## 6. Prepare Play Console and store assets

1. Create/verify the Google Play developer account and complete any identity,
   contact, and payment-profile verification Play Console requests.
2. Create the app in Play Console with the correct app name, default language,
   app/game classification, and free/paid status. Confirm the application ID
   is exactly `com.zeroone.makerhub`.
3. Enroll in Play App Signing and use the generated app-signing key unless
   there is a specific, well-understood reason to provide a different key.
4. Complete the app dashboard, policy declarations, target audience,
   content-rating questionnaire, ads declaration, app-access instructions,
   Data safety form, and privacy-policy link.
5. Prepare a concise store title and description, support email/contact and
   website, a high-resolution 512x512 Play listing icon, phone screenshots,
   and any required feature graphic or tablet screenshots. Use current
   dimensions and file limits shown in Play Console. The existing launcher
   icon source is only 124x124; do not upscale it blindly for the listing.
6. Make screenshots representative of the current production build. Do not
   imply hardware support, security, safety, or compatibility that has not
   been verified.
7. Give reviewers clear app-access notes. If no account is required, say so
   and explain how to use Mock mode to explore without hardware. Explain
   feature-triggered permissions and how to stop camera/network sharing.

Check store listing localization and availability by country. If the app is
English-only, state that accurately rather than suggesting translations that
are not shipped.

## 7. Test through Play Console and publish

Use this release progression:

1. **Internal testing:** Upload the signed AAB. Install from the Play opt-in
   link on the target phone and verify Play App Signing, installation,
   upgrades, permissions, and release-only behavior.
2. **Closed testing:** Recruit testers who represent the intended audience.
   Give them a test plan and a clear feedback channel. Fix issues and upload
   new version codes as needed.
3. **Production access requirement:** For personal developer accounts created
   after 2023-11-13, Google currently requires a closed test with at least 12
   testers opted in continuously for at least 14 days, followed by a
   production-access application in Play Console. Confirm whether this applies
   to your account and the current requirement in Console.
4. **Review and rollout:** Inspect the pre-launch report, policy status, and
   generated device APKs. Submit the production release and use a staged
   rollout if available. Watch for review messages before increasing rollout.
5. **After release:** Monitor Play Console vitals, crashes/ANRs, reviews,
   permission complaints, and device compatibility. Have a tested hotfix plan
   and retain the exact source, AAB, symbols, and signing-key backups for every
   release.

For each update, increase the version code, rebuild with the production
upload key, retest the release candidate, complete any changed policy/data
declarations, and submit a new AAB.

## Official references

- [Google Play target API level requirements](https://developer.android.com/google/play/requirements/target-sdk)
- [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
- [Build and upload an Android App Bundle](https://developer.android.com/studio/publish/upload-bundle)
- [Play Console testing requirements for new personal developer accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Google Play Data safety section](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Prepare your app for Play review, including privacy policy and app-content declarations](https://support.google.com/googleplay/android-developer/answer/9859455)
- [Permissions and APIs that access sensitive information — upcoming changes](https://support.google.com/googleplay/android-developer/answer/16909972)
- [Foreground service and full-screen intent requirements](https://support.google.com/googleplay/android-developer/answer/13392821)
