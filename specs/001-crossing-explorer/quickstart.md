# GateWise Mobile UI Validation Quickstart

This guide covers the Flutter mobile app and its local fixture-based validation.

## Prerequisites

- Flutter stable SDK installed and its bundled Dart SDK available.
- Android SDK and an Android emulator or device configured.
- Location services enabled on the test device to verify the successful Nearby flow;
  denial/unavailable behavior is also tested.
- The GateWise project opened from the repository root.

## Build and Automated Checks

From the repository root:

```powershell
Set-Location mobile
flutter pub get
dart format --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

With an Android emulator/device running, execute the end-to-end navigation checks:

```powershell
flutter test integration_test
```

Launch the prototype on an Android device:

```powershell
flutter run -d <android-device-id>
```

Expected: dependencies resolve from declared packages/assets, analysis and tests pass,
and the app opens without backend credentials. Bundled screens/data work offline;
Nearby depends on the operating system providing a foreground location fix and fails
gracefully if one is unavailable.

The app's loaded sample predictions are explicitly labeled as sample/not live. To keep
the demo usable across sessions, current sample status/train timestamps are refreshed
when loaded; intentionally stale and missing-data samples remain stale or unavailable.

## Manual Acceptance Scenarios

1. Search for a partial crossing name; verify similar names can be distinguished and
   selecting a result opens that exact crossing.
2. Select Nearby and grant foreground location permission; verify sample crossings are
   filtered by the current location. Deny permission and verify search/map remain usable.
3. Open a crossing from a map marker, recent item, notice, and route impact; verify all
   paths use the same stable crossing identity.
4. Inspect mock trains in both directions. Verify number/name, direction, distance, ETA,
   and last-update time are shown only when available.
5. Use fixtures with timestamps at two minutes and just over two minutes. Verify only
   data older than two minutes is stale; stale/missing data presents UNKNOWN.
6. Verify prediction labels and evidence text. No normal mock screen may imply that a
   physical gate is closed based only on train location.
7. Toggle “Notify me”; verify the UI state changes locally and no push, network request,
   or notification delivery occurs.
8. Enter an origin and destination; compare route options, crossing delays, and the
   recommended-route rationale. Open crossing details and verify an available
   alternative-route suggestion is linked to its route. Missing estimates must be
   labeled unavailable.
9. Test representative Android viewport sizes and increased text scaling; all primary
   actions and status details remain readable, reachable, not color-dependent, and
   meet the planned text contrast threshold.

## First-Time Usability Validation

Recruit 10 participants who have not used the prototype. Ask each participant to:

1. Find a crossing using only a partial name and open it.
2. Explain whether the displayed status is predicted or telemetry-confirmed.
3. Return to Home without assistance.

Record the participant count and task outcomes. Success criterion: at least 9 of
10 participants complete all three tasks without assistance.

## Network Boundary Check

The screens and mock railway data should run with networking disabled. Nearby uses only
the operating system's foreground location provider. No request to a backend, RailRadar,
OpenStreetMap, or a font service is expected.
