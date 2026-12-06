# Research: GateWise Crossing Explorer

## Decisions

### Flutter application architecture

**Decision**: Use feature-based modules with a clear UI/presentation layer and data
layer, repository abstractions, immutable models, and lightweight ViewModels. Keep a
domain layer for crossing freshness/evidence rules and route ranking; do not introduce
use cases for simple presentation-only operations.

**Rationale**: Flutter's architecture guidance strongly recommends UI/data separation,
repositories, ViewModels, and immutable models. It describes the domain layer as
conditional when logic becomes complex or is repeated. GateWise has explicit
status/freshness rules and route recommendation behavior, but the client is a small
three-screen mock-data prototype, so a narrow domain layer is appropriate without
building a broad framework.

**Alternatives considered**: A widget-only design was rejected because it couples
presentation to data loading and makes safety-state testing harder. A full multi-module
Clean Architecture with a use case for every action was rejected as unnecessary for
this prototype.

**Sources**:
- [Flutter app architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- [Flutter app architecture overview](https://docs.flutter.dev/app-architecture)

### Dependency injection and UI state

**Decision**: Define repository contracts and inject mock implementations through
constructors from the app composition root. Use SDK `ChangeNotifier`/`ListenableBuilder`
for screen state only where a view needs to observe changes. Do not add a provider or
state-management package in the initial feature.

**Rationale**: Dependency injection and repository abstractions keep the UI independent
of data sources. Constructor injection is sufficient for the few repositories in this
prototype and makes tests simple to configure. Flutter documents `ChangeNotifier` and
Listenables as an SDK option while noting that state-management selection depends on
the app.

**Alternatives considered**: The Flutter architecture guide recommends `provider` for
dependency injection, and packages such as Riverpod offer broader state-management
features. They are deferred because this scope has a fixed mock repository graph and
does not require runtime service replacement or complex shared state.

**Sources**:
- [Flutter app architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)

### Navigation

**Decision**: Use Flutter's built-in `Navigator` with `MaterialPageRoute` for Explore,
crossing details, and journey comparison. Keep the three requested screens as the
complete feature scope; do not add a separate Alerts screen. Treat the design image's
“My commute”/“Alerts” labels as visual references, not extra requirements.

**Rationale**: The mobile app has a small forward/back stack and no deep-link
requirement in the specification. Flutter documents Navigator as suitable for small
applications; the screen flow does not justify a routing dependency.

**Alternatives considered**: `go_router` is recommended for more advanced routing and
deep links, but those needs are not part of this feature. Named routes are also
unnecessary; use typed page construction rather than introducing a routing package.

**Sources**:
- [Flutter navigation and routing](https://docs.flutter.dev/ui/navigation)

### Nearby device location

**Decision**: Use the `geolocator` Flutter plugin as a thin adapter for an explicit,
foreground-only location request when the commuter taps Nearby. On Android request
coarse and fine permissions together so the user can choose approximate or precise
location; on iOS use when-in-use permission when iOS support is enabled. Do not request
background updates. Keep the provider injectable so tests can fake available, denied,
and unavailable results. Do not send coordinates to a geocoding or map service.

**Rationale**: The feature specification requires nearby discovery and graceful handling
when location is denied or unavailable. Flutter does not provide a built-in geolocation
API; `geolocator` wraps platform location services on Android/iOS. Its current pub.dev
listing is 14.1.2 and advertises both target platforms. This is the one non-SDK plugin
justified by the functional scope. The location is used only to filter local sample
crossings and is not persisted.

**Alternatives considered**: A fixed sample coordinate would not represent a nearby
request from the commuter. Writing platform channels would duplicate maintained
cross-platform permission/location behavior. Continuous/background location is outside
the user-initiated discovery need and is rejected.

**Sources**:
- [Geolocator package](https://pub.dev/packages/geolocator)

### Material 3 and design tokens

**Decision**: Use Flutter's built-in Material 3 widgets and one app-level theme backed
by centralized GateWise color, type, spacing, and component tokens. Keep screen
components consuming the shared theme instead of hardcoding styles.

**Rationale**: Material Design is supported by Flutter, and the requested palette and
reference screens can be represented through a shared theme and reusable widgets
without an extra design-system package.

**Alternatives considered**: A custom component system independent of Material was
rejected because the brief explicitly selects Material 3. Per-screen colors and
typography were rejected because they create inconsistent styling.

**Sources**:
- [Material Design for Flutter](https://docs.flutter.dev/ui/design/material)
- [Material 3 developer documentation for Flutter](https://m3.material.io/develop/flutter)

### Palette contrast

**Decision**: Retain the specified colors as design tokens, but define accessible
foreground variants for small text where a specified accent fails normal-text contrast.
Use semantic icons/text as well as color for crossing states.

**Rationale**: Flutter's accessibility checklist encourages at least 4.5:1 contrast
for text and backgrounds. Measured ratios are:

| Foreground | Background | Contrast | Use |
|---|---|---:|---|
| `#087F83` | `#FFFFFF` | 4.80:1 | Primary text/buttons on white |
| `#087F83` | `#F2F6F6` | 4.41:1 | Avoid for small text; use dark teal |
| `#0B5F63` | `#FFFFFF` | 7.42:1 | High-contrast teal text |
| `#F28C28` | `#FFFFFF` | 2.45:1 | Accent/fill, not small text |
| `#D94841` | `#FFFFFF` | 4.24:1 | Accent/fill, not small text |
| `#607D80` | `#FFFFFF` | 4.43:1 | Large/decorative text only |
| `#5A7477` | `#F2F6F6` | 4.59:1 | Derived secondary text |
| `#B3261E` | `#FFFFFF` | 6.54:1 | Derived critical text |
| `#2E7D32` | `#FFFFFF` | 5.13:1 | Safe/open state text |

Use the specified orange with dark primary text (`#263238`, 5.36:1 on orange), and
reserve critical red for accents or pair it with an accessible text/surface token.

**Alternatives considered**: Using every supplied color as foreground text was rejected
because orange, red, and secondary text do not all meet the normal-text threshold on
white. Replacing the complete palette was rejected because the brief specifies it.

**Sources**:
- [Flutter accessibility](https://docs.flutter.dev/ui/accessibility)
- [WCAG 2.2, Contrast Minimum](https://www.w3.org/TR/WCAG22/#contrast-minimum)

### Inter font assets

**Decision**: Bundle only the Inter weights/styles used by the interface as local
TrueType/OpenType assets and include the font's SIL Open Font License text.

**Rationale**: Flutter documents app-bundled custom fonts declared in `pubspec.yaml`;
local bundling avoids runtime font fetching and works with the mock/offline prototype.
The Inter project's license permits bundling when the required copyright/license notice
is included.

**Alternatives considered**: Fetching fonts at runtime or adding a Google Fonts package
was rejected because the app must be deterministic and offline-capable in this scope.

**Sources**:
- [Flutter custom fonts recipe](https://docs.flutter.dev/cookbook/design/fonts)
- [Inter font license](https://github.com/rsms/inter/blob/master/LICENSE.txt)

### Test strategy

**Decision**: Use Dart/Flutter SDK testing facilities: unit tests for data/model rules,
widget tests for screens and reusable components, and a small set of device/emulator
integration tests for key navigation flows. Add accessibility and responsive viewport
checks to widget-level validation.

**Rationale**: Flutter describes unit, widget, and integration tests as complementary,
with integration tests providing confidence across complete flows at higher cost. The
feature's data is local, so tests can remain deterministic and network-independent.

**Alternatives considered**: An integration-test-only suite was rejected because it is
slower and more expensive to maintain; adding third-party test frameworks is unnecessary
for the requested coverage.

**Sources**:
- [Testing Flutter apps](https://docs.flutter.dev/testing/overview)
- [Flutter integration tests](https://docs.flutter.dev/testing/integration-tests)

## Project Findings and Constraints

- The repository has empty `mobile/` and `backend/` directories; no Flutter manifest,
  source code, tests, or package choices are present to preserve.
- `design/Gatewise.png` is available and shows Explore, crossing details, and journey
  comparison concepts. It is a visual reference, not a live map tile source.
- The feature uses local mock JSON only. No Java backend, PostgreSQL, RailRadar,
  OpenStreetMap API, network client, or notification delivery is introduced.
- The specification defines data older than two minutes as stale. Missing/stale data
  displays UNKNOWN; CLOSED is not a prediction and requires telemetry evidence. Any
  test fixture simulating telemetry must be explicitly identified as sample/test data.
- The latest brief adds a mock “Notify me” toggle. It stores transient UI state only,
  with no push delivery or persistence.
- Nearby discovery requires foreground device location only after an explicit user
  action. The prototype uses those coordinates against local sample crossings and
  stores no location history.
- Flutter's official documentation currently reflects Flutter 3.50, but the project
  has no SDK pin. At scaffold time, record and pin the stable SDK available in the
  development environment rather than guessing a patch release here.
