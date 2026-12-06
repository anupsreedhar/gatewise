# Implementation Plan: GateWise Crossing Explorer

**Branch**: `001-crossing-explorer` | **Date**: 2026-11-25 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-crossing-explorer/spec.md`

## Summary

Deliver a polished, accessible three-screen GateWise Android mobile UI, with future iOS
support, using Flutter/Dart, Material 3, Inter, the provided `design/Gatewise.png`, and
mock repositories/data. Organize code by feature with presentation, domain, and data
boundaries; centralize the visual system; keep map and notification behavior local/mock.
Do not build backend services or connect to RailRadar/OpenStreetMap. A crossing
subscription is an in-memory UI toggle only, with no notification delivery.

## Technical Context

**Language/Version**: Dart with Flutter; no SDK version is pinned because `mobile/` is
currently empty. Pin the installed stable Flutter/Dart SDK when scaffolding the app.

**Primary Dependencies**: Flutter SDK with Material 3; SDK-provided `flutter_test`,
`integration_test`, `ChangeNotifier`, `ListenableBuilder`, and `Navigator`; `geolocator`
for user-triggered foreground device location. Bundle Inter font assets. No third-party
map, state-management, routing, or networking dependency is planned.

**Storage**: Bundled mock JSON assets; transient in-memory UI state for recent crossings
and mock subscription toggles. Device coordinates are used for nearby lookup and not
persisted. No database or remote service in this feature.

**Testing**: Flutter unit and widget tests, navigation/integration tests, and responsive
layout checks on representative Android sizes; include loading, empty, stale, unavailable,
and telemetry-evidence states.

**Target Platform**: Android first; keep layout and application structure compatible
with future iOS support.

**Project Type**: Cross-platform mobile application (Flutter UI only).

**Performance Goals**: No numeric performance target is specified; interactions and
screen transitions must remain responsive on supported Android devices.

**Constraints**: Material 3; Inter typography; exact user-provided color tokens;
accessible contrast; no backend, RailRadar, OpenStreetMap APIs, or push delivery;
mock-only railway data; on-demand foreground location only, no background tracking;
CLOSED must only be telemetry-confirmed, otherwise present prediction or UNKNOWN. The
constitution's Java 21/Spring Boot/PostgreSQL with PostGIS/REST JSON backend remains a
separate future scope and is not modified here.

**Scale/Scope**: Three primary screens (Explore, crossing details, journey comparison),
shared design-system components, reusable crossing/train/route cards, and local mock data.

## Constitution Check

*Gate: evaluated before Phase 0 research; re-evaluate after Phase 1 design.*

| Principle | Gate for this plan | Result |
|---|---|---|
| Clean Architecture and separation of concerns | Feature-based UI modules; separate presentation, domain, and data responsibilities; constructor-injected mock repositories | PASS |
| Safe and honest crossing predictions | Show prediction evidence and data freshness; stale/missing data becomes UNKNOWN; CLOSED is not inferred from train positions | PASS |
| Isolated integrations and protected configuration | No live provider/client/backend calls or credentials; keep repository boundary suitable for a later REST source | PASS |
| Independently verified business logic | Test UI/domain presentation rules with fixtures; no prediction algorithm or Java port is in scope | PASS (algorithm work out of scope) |
| Modular, maintainable, independently deployable applications | Create only the mobile client under `mobile/`; avoid unnecessary packages and document design decisions | PASS |

No constitution violations are planned. Gate interpretation for CLOSED is strict:
normal prototype data cannot claim real gate telemetry. A test-only fixture may
simulate telemetry confirmation only when it is visibly identified as simulated test
data; otherwise the UI shows a predicted status or UNKNOWN.

## Project Structure

### Documentation (this feature)

```text
specs/001-crossing-explorer/
├── plan.md              # This file (/speckit-plan command output)
├── research.md          # Phase 0 output (/speckit-plan command)
├── data-model.md        # Phase 1 output (/speckit-plan command)
├── quickstart.md        # Phase 1 output (/speckit-plan command)
├── contracts/           # Phase 1 output (/speckit-plan command)
└── tasks.md             # Phase 2 output (/speckit-tasks command - NOT created by /speckit-plan)
```

### Source Code (repository root; Flutter application in `mobile/`)

```text
mobile/
├── pubspec.yaml
├── assets/
│   ├── fonts/                 # Inter font family and license
│   └── mock/                  # crossing, station, train, route, notice, suggestion JSON
├── lib/
│   ├── main.dart
│   ├── app/                   # app shell and navigation
│   ├── core/
│   │   ├── design_system/     # colors, typography, spacing, theme
│   │   └── location/          # foreground geolocator provider adapter
│   ├── ui/
│   │   └── core/              # shared buttons, cards, status and train indicators
│   └── features/
│       ├── explore/
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/  # views, viewmodels, feature-only widgets
│       ├── crossing_details/
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       └── journey/
│           ├── data/
│           ├── domain/
│           └── presentation/
├── test/
│   ├── core/
│   └── features/
└── integration_test/
```

**Structure Decision**: Use feature-first modules under the currently empty `mobile/`
directory, with layer separation within each feature and shared design primitives in
`core/design_system/` and `ui/core/`. Isolate the on-demand OS location plugin behind a
small provider adapter; request foreground permission only after Nearby is selected,
never request background access, and discard coordinates after finding nearby samples.
Use immutable domain models, repository
interfaces, simple ViewModels, and constructor injection. Use `ChangeNotifier` and
`ListenableBuilder` for the limited UI state; avoid a service-locator or state-management
package. Use `Navigator`/`MaterialPageRoute` for the simple screen stack, not named
routes or a routing package. Mock repositories load bundled JSON; screens depend on
domain repository interfaces. Keep a local illustrative map surface with sample
markers/routes and add no map SDK or live map service. Use the existing Gatewise.png
as the visual reference, not as a runtime map or font asset. The existing `backend/`
directory remains untouched.

## UI and Design-System Architecture

- Build a Material 3 app theme around the supplied tokens: primary teal `#087F83`,
  dark teal `#0B5F63`, warning orange `#F28C28`, critical red `#D94841`,
  background `#F2F6F6`, surface white `#FFFFFF`, primary text `#263238`, and
  secondary accent `#607D80`. Use `#2E7D32` for safe/open states. Contrast checks
  give primary teal 4.80:1 and dark teal 7.42:1 on white; orange 2.45:1, red 4.24:1,
  and `#607D80` 4.43:1 on white do not meet 4.5:1 for normal text. Primary teal is
  4.41:1 on `#F2F6F6`, so use dark teal for text on that background. Use orange/red as
  accents or surfaces with accessible foregrounds; use a derived secondary-text token
  such as `#5A7477` (5.00:1 on white, 4.59:1 on `#F2F6F6`) for normal secondary text.
  The specified red `#D94841` is 4.24:1 on white and must not be used as small text;
  use it as an accent/surface with dark text, or use `#B3261E` for critical text
  (6.54:1 on white). The safe/open green token `#2E7D32` is 5.13:1 on white.
- Bundle Inter TTF/OTF files as app assets with the SIL Open Font License and
  centralize text styles, spacing, radii, elevation, and component themes. Do not set
  screen-specific hardcoded colors or typography.
- Reuse components for crossing cards, status/evidence badges, train rows, estimate
  panels, route cards, buttons, and the mock map canvas.
- Crossing details show the status evidence, train estimates, predicted wait range,
  optional mock alternative-route suggestion, and the mock subscription toggle.
- Journey comparison presents origin/destination, local route paths, multiple options,
  estimated journey duration, crossing delays, and the recommendation rationale.
- Use Explore as the entry point, push crossing details from crossing/map/list links,
  and navigate to journey comparison from journey entry points. Keep scope to the
  three specified screens; do not add an Alerts screen from reference-image decoration.
- A “Notify me” control toggles local mock subscription state only. It sends no
  notification and does not add push, persistence, or backend behavior.
- All status indicators include text/icons and evidence labels; color is never the
  only signal. Orange/red fills use accessible foreground treatment rather than relying
  on low-contrast orange/red text on white.

## Data and Mock-Repository Design

- Define crossing, station, train observation, route, crossing-impact estimate,
  alternative-route suggestion, in-app closure notice, ephemeral location fix, and
  mock subscription records in `data-model.md`.
- Include stable crossing IDs, coordinates, related station IDs, update timestamps,
  status evidence (`predicted` versus `telemetry-confirmed`), and optional train/ETA
  fields.
- Use bundled fixtures for normal, multiple-direction, missing, stale (>2 minutes),
  unavailable, and telemetry-state tests. A fixture may simulate telemetry only in
  clearly labeled test/demo data; it must never be represented as actual live telemetry.
- Put JSON loading behind repository abstractions with constructor injection. A later
  REST repository can implement the same boundary, but no HTTP client or API calls are
  included now.
- Put `geolocator` behind a foreground-only location-provider abstraction; use the
  fix only to filter local mock crossings and discard it after the lookup.
- Keep recent-crossing and subscription UI state in memory for the prototype. The
  recommended route follows the spec: shortest estimated total trip time including
  crossing wait, with distance as a tie-breaker.

## Testing Strategy

- Unit-test JSON parsing, repository behavior, status/evidence formatting, stale-age
  handling, and route recommendation ordering.
- Inject a fake location provider in tests to cover permission denied, service
  unavailable, and nearby-result behavior without native permission dialogs.
- Widget-test each screen and shared components, including all statuses, accessibility
  labels, no-data/error/loading states, and mock subscription toggling.
- Test Explore → details → back, Explore → journey, and route → crossing-details flows.
- Exercise narrow and larger Android viewports, text scaling, and contrast/semantic
  indicators. Keep tests deterministic and network-independent.
- Keep unit and widget coverage broad; use a small number of end-to-end integration
  tests for the critical screen-navigation journeys.

## Implementation Sequence

1. Scaffold `mobile/`, pin the available stable Flutter/Dart SDK, add Material 3
   theme/design tokens and Inter assets/license, and isolate foreground location
   access behind a provider adapter.
2. Define domain entities and repository contracts; add bundled mock JSON and local
   repository implementations with freshness/evidence handling.
3. Build shared widgets and the mock map surface; implement Home/Explore, crossing
   details, and journey comparison with responsive navigation.
4. Add in-memory recent/subscription state and user-facing empty/loading/error states.
5. Add unit/widget/navigation/responsive tests, run analyzer/tests, and validate against
   the Gatewise.png reference and acceptance criteria.

## Post-Design Constitution Check

| Principle | Design evidence | Result |
|---|---|---|
| Clean Architecture and separation of concerns | Feature modules separate views/ViewModels, domain rules, and mock repositories; design tokens and shared UI components are centralized | PASS |
| Safe and honest crossing predictions | Freshness/evidence model maps stale or missing data to UNKNOWN; CLOSED requires telemetry evidence and any simulated fixture is labeled | PASS |
| Isolated integrations and protected configuration | Only local fixtures and an on-demand OS location provider are used; no credentials or remote railway/map services | PASS |
| Independently verified business logic | Freshness, status display, repository parsing, and route ranking have deterministic unit/widget coverage; algorithm validation/Java port remains out of scope | PASS |
| Modular, maintainable, independently deployable applications | Only `mobile/` is planned; no backend changes or unnecessary framework packages | PASS |

No post-design constitution violations remain.

## Resolved Planning Decisions

- The implementation brief's notification subscription is interpreted as a mock-only
  on/off UI toggle, consistent with the spec's in-app-only/no-push scope. The additional
  Alerts/My commute concepts in the reference image do not add screens: only the three
  specified feature screens are planned.
- The latest planning brief makes `design/Gatewise.png` the primary visual guide. This
  supplements spec FR-023; retain the written palette and use the image to guide layout
  and hierarchy.

