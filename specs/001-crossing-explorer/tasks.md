---
description: "Implementation tasks for the GateWise Flutter crossing explorer"
---

# Tasks: GateWise Crossing Explorer

**Input**: Design documents in `specs/001-crossing-explorer/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, and
`contracts/mobile-data-boundaries.md`

**Scope**: Flutter/Dart mobile UI with local JSON fixtures only. Do not implement
Java/Spring services, database access, RailRadar, OpenStreetMap APIs, or notification
delivery. The `AlternativeRouteSuggestion` and `MockSubscription` tasks below follow
the approved plan and data model; they remain mock-only.

**Tests**: Unit, widget, and navigation tests are requested. For each story, write the
listed tests before implementing the behavior they cover and verify the tests fail for
the missing behavior before completing implementation.

**Organization**: Tasks are grouped by the three prioritized user stories in `spec.md`.
Cross-story design primitives and app setup are in the first two phases.

## Format

- Every task uses `- [ ] T### [P?] [US#?] Description with a concrete file path`.
- `[P]` is used only when the task can proceed independently in different files.
- Story tasks carry `[US1]`, `[US2]`, or `[US3]`; setup, foundational, and polish tasks
  have no story label.
- Each task includes a concise acceptance condition. `data-model.md` citations identify
  the canonical field constraints; do not copy those constraints into implementation.

## Phase 1: Setup

**Purpose**: Create the mobile application shell and install only dependencies required
by the approved mobile plan.

- [ ] T001 Create the Flutter app under `mobile/` with Android and future iOS platform
  scaffolding, `mobile/pubspec.yaml`, and `mobile/lib/main.dart`; acceptance: the
  scaffold builds on Android and contains no backend or network integration.
- [X] T002 Pin the installed stable Flutter SDK in `mobile/.fvmrc` and configure
  `mobile/analysis_options.yaml` with the Flutter lint baseline; acceptance: the pin
  matches the SDK used to scaffold, and `flutter analyze` reports no scaffold issues.
- [X] T003 Add the `geolocator` dependency and foreground-only location permission
  declarations in `mobile/pubspec.yaml`, `mobile/android/app/src/main/AndroidManifest.xml`,
  and `mobile/ios/Runner/Info.plist`; acceptance: Nearby can request location only
  while in use, with no background-location permission or tracking configuration.
- [X] T004 Bundle the Inter font weights used by the UI and the upstream SIL Open Font
  License under `mobile/assets/fonts/`, and declare them in `mobile/pubspec.yaml`;
  acceptance: the application can load Inter offline and the license accompanies the
  bundled fonts.

---

## Phase 2: Foundational

**Purpose**: Establish the shared Material 3 design system, app shell, navigation
primitives, and status vocabulary before implementing screens.

**Blocking**: Complete this phase before beginning user-story work.

- [X] T005 Implement centralized GateWise Material 3 colors, typography, spacing, and
  theme in `mobile/lib/core/design_system/app_colors.dart`,
  `mobile/lib/core/design_system/app_typography.dart`,
  `mobile/lib/core/design_system/app_spacing.dart`, and
  `mobile/lib/core/design_system/app_theme.dart`; acceptance: the theme applies the
  specified palette, Inter, reusable component styles, and accessible foreground
  variants without screen-local style constants.
- [X] T006 Add design-system unit tests in `mobile/test/core/design_system/app_theme_test.dart`;
  acceptance: tests verify Material 3 is enabled, required palette tokens are present,
  and normal text uses the planned high-contrast variants.
- [X] T007 Create the app composition root, app bar, primary action button, and typed
  page-push helper in `mobile/lib/main.dart`, `mobile/lib/app/gatewise_app.dart`,
  `mobile/lib/app/app_navigator.dart`,
  `mobile/lib/ui/core/widgets/gatewise_app_bar.dart`, and
  `mobile/lib/ui/core/widgets/primary_action_button.dart`; acceptance: `main.dart`
  launches the themed app and shared navigation/actions use reusable components.
- [X] T008 Define shared crossing status and evidence types in
  `mobile/lib/core/domain/crossing_status.dart` and the shared wait-range model in
  `mobile/lib/core/domain/duration_range.dart`; implement the canonical
  `CrossingStatusSnapshot.status`, `.evidence`, `.updatedAt`, and `.explanation`
  definitions and `DurationRange.minimumSeconds`, `.maximumSeconds` definitions from
  `specs/001-crossing-explorer/data-model.md`; acceptance: the status model supports
  exactly OPEN, APPROACHING, CLOSING, CLOSED, UNKNOWN and PREDICTED or
  TELEMETRY_CONFIRMED evidence, and the wait range is reusable by crossings and routes.
- [X] T009 Write status-badge widget tests in
  `mobile/test/ui/core/widgets/status_badge_test.dart`; acceptance: tests require
  readable status text, an evidence label, semantic meaning beyond color, and visibly
  distinct predicted versus telemetry-confirmed labels.
- [X] T010 Implement the reusable status badge in
  `mobile/lib/ui/core/widgets/status_badge.dart`; acceptance: it renders every
  supported status and evidence state using shared theme tokens and accessible
  semantics.

**Checkpoint**: Flutter shell, theme, shared navigation primitives, and status
vocabulary are ready for screen development.

---

## Phase 3: User Story 1 - Find a Crossing (Priority: P1)

**Goal**: Find crossings by partial name or nearby location, distinguish similar
results, and access map markers, notices, recents, and journey planning.

**Independent Test**: Load local sample crossings; search by a case-insensitive partial
name, distinguish similar names by location/station, open a result, and verify nearby,
map, notice, recent, and journey-entry states. Denying location must not disable search
or map exploration.

### Tests for User Story 1

- [X] T011 [US1] Write crossing-model and Explore-repository tests in
  `mobile/test/features/explore/domain/crossing_models_test.dart` and
  `mobile/test/features/explore/data/mock_explore_repository_test.dart`; acceptance:
  tests cover case-insensitive partial matching, similarly named distinct IDs,
  station/location disambiguation, no matches, notice links, and recents ordered by
  latest view.

### Implementation for User Story 1

- [X] T012 [P] [US1] Implement `Crossing`, `GeoPoint`, and `Station` in
  `mobile/lib/features/explore/domain/models/crossing.dart` and
  `mobile/lib/features/explore/domain/models/station.dart`; use the field definitions
  in `specs/001-crossing-explorer/data-model.md` for `Crossing.id`, `.name`,
  `.location`, `.stationIds`, `.statusSnapshot`, `.trainObservationIds`,
  `.predictedWait`, `.updatedAt`; `GeoPoint.latitude`, `.longitude`; and
  `Station.id`, `.name`, `.location`; acceptance: models preserve stable identity and
  optional associated data without inventing missing values.
- [X] T013 [P] [US1] Implement `LocationFix`, `ClosureNotice`, and `RecentCrossing` in
  `mobile/lib/features/explore/domain/models/location_fix.dart`,
  `mobile/lib/features/explore/domain/models/closure_notice.dart`, and
  `mobile/lib/features/explore/domain/models/recent_crossing.dart`; use the canonical
  definitions in `specs/001-crossing-explorer/data-model.md` for `LocationFix.point`,
  `.accuracyMeters`, `.capturedAt`; `ClosureNotice.id`, `.crossingId`, `.message`,
  `.createdAt`; and `RecentCrossing.crossingId`, `.viewedAt`; acceptance: the types
  represent unavailable location explicitly and keep recents/notices linked by ID.
- [X] T014 [US1] Add local crossing, station, and predicted-notice fixtures plus the
  mock Explore repository in `mobile/assets/mock/crossings.json`,
  `mobile/assets/mock/stations.json`, `mobile/assets/mock/notices.json`, and
  `mobile/lib/features/explore/data/mock_explore_repository.dart`; acceptance:
  repository supports partial search and stable-ID lookup, surfaces explicit
  empty/error results, and reads only bundled JSON.
- [X] T015 [P] [US1] Write foreground-location adapter tests in
  `mobile/test/core/location/geolocator_location_provider_test.dart`; acceptance:
  fake platform results cover granted, denied, service-disabled, and unavailable
  states without showing native permission dialogs.
- [X] T016 [US1] Implement the foreground-only geolocator adapter and local nearby
  crossing lookup in `mobile/lib/core/location/geolocator_location_provider.dart`
  and `mobile/lib/features/explore/data/nearby_crossing_lookup.dart`; acceptance:
  location is requested only after Nearby is selected, used only against local
  fixtures, discarded after lookup, and failures leave manual search available.
- [X] T017 [P] [US1] Implement reusable crossing-card and local mock-map widgets in
  `mobile/lib/ui/core/widgets/crossing_card.dart` and
  `mobile/lib/ui/core/widgets/mock_crossing_map.dart`; acceptance: cards distinguish
  similar crossings using available location/station information and map markers emit
  the stable crossing ID without loading map tiles or making network requests.
- [X] T018 [US1] Write Explore-screen widget tests in
  `mobile/test/features/explore/presentation/explore_screen_test.dart`; acceptance:
  tests cover loading, populated, no-search-match, unavailable-location, no-nearby,
  error, notices, recent items, map interactions, and the journey-entry callback.
- [X] T019 [US1] Implement Explore screen and view state in
  `mobile/lib/features/explore/presentation/explore_screen.dart` and
  `mobile/lib/features/explore/presentation/explore_view_model.dart`; acceptance:
  search is case-insensitive and partial, all crossing links preserve IDs, notices are
  labeled predicted, recents update on open, and every required loading/empty/error
  state remains usable.

**Checkpoint**: A commuter can find and select the intended sample crossing without
network or backend access.

---

## Phase 4: User Story 2 - Understand Crossing Status (Priority: P1)

**Goal**: Explain crossing status and train observations accurately, including
freshness, unavailable estimates, direction, and telemetry evidence.

**Independent Test**: Open fixtures for predicted states, both train directions,
missing/stale observations, and a clearly marked telemetry test fixture. Verify stale
or missing data resolves to UNKNOWN, CLOSED requires confirmation, and no unavailable
estimate is shown as zero.

### Tests for User Story 2

- [X] T020 [US2] Write status-resolution and train-model unit tests in
  `mobile/test/features/crossing_details/domain/crossing_status_resolver_test.dart`
  and `mobile/test/features/crossing_details/domain/train_observation_test.dart`;
  acceptance: cases cover exactly-two-minute versus older-than-two-minute data,
  missing timestamps, unavailable estimates, opposite train directions, and rejection
  of CLOSED without telemetry evidence.

### Implementation for User Story 2

- [X] T021 [US2] Implement `TrainObservation` and the crossing
  status resolver in `mobile/lib/features/crossing_details/domain/models/train_observation.dart`,
  `mobile/lib/features/crossing_details/domain/crossing_status_resolver.dart`; use
  `specs/001-crossing-explorer/data-model.md` as the canonical source for
  `TrainObservation.trainId`, `.crossingId`, `.number`, `.name`, `.direction`,
  `.distanceMeters`, `.arrivalInSeconds`, and `.updatedAt`; acceptance: absent or
  stale data resolves to UNKNOWN and distance/arrival estimates are never fabricated.
- [X] T022 [P] [US2] Implement `AlternativeRouteSuggestion` and transient
  `MockSubscription` types in
  `mobile/lib/features/crossing_details/domain/models/alternative_route_suggestion.dart`
  and `mobile/lib/features/crossing_details/domain/models/mock_subscription.dart`;
  cite the field definitions in `specs/001-crossing-explorer/data-model.md` for
  `AlternativeRouteSuggestion.id`, `.crossingId`, `.routeId`,
  `.estimatedTimeSavedSeconds`, `.reason`, and `MockSubscription.crossingId`,
  `.isSubscribed`; acceptance: a suggestion identifies its target route and a
  subscription can change only in memory.
- [X] T023 [US2] Add crossing-detail mock fixtures and repository in
  `mobile/assets/mock/trains.json`,
  `mobile/assets/mock/alternative_route_suggestions.json`,
  `mobile/test/fixtures/telemetry_confirmed_crossing.json`, and
  `mobile/lib/features/crossing_details/data/mock_crossing_details_repository.dart`;
  acceptance: normal app fixtures contain predictions only, the telemetry fixture is
  clearly test-only, and the repository returns explicit missing/error results.
- [X] T024 [US2] Write crossing-details widget tests in
  `mobile/test/features/crossing_details/presentation/crossing_details_screen_test.dart`;
  acceptance: tests cover each status/evidence label, multiple train rows, missing
  station/train data, stale and unavailable states, wait estimates, alternative-route
  suggestions, mock subscription toggling, and loading/error states.
- [X] T025 [US2] Implement reusable train and estimate panels in
  `mobile/lib/features/crossing_details/presentation/widgets/train_observation_tile.dart`,
  `mobile/lib/features/crossing_details/presentation/widgets/wait_estimate_panel.dart`,
  and `mobile/lib/features/crossing_details/presentation/widgets/alternative_route_card.dart`;
  acceptance: optional train fields and wait/saved-time estimates are omitted or
  labeled unavailable rather than replaced with zero.
- [X] T026 [US2] Implement the crossing-details view model and screen in
  `mobile/lib/features/crossing_details/presentation/crossing_details_view_model.dart`
  and `mobile/lib/features/crossing_details/presentation/crossing_details_screen.dart`;
  acceptance: the screen shows name, location, stations, status evidence, last update,
  every available train field, and safe stale/unavailable messaging without implying
  real telemetry in normal mock use.

**Checkpoint**: A selected crossing has a truthful, testable explanation of its
status and available train information.

---

## Phase 5: User Story 3 - Compare Journeys (Priority: P2)

**Goal**: Compare sample routes for entered origin/destination, show crossing impacts
and estimated waits, and explain the recommended route.

**Independent Test**: Enter a valid pair with multiple sample routes and verify route
times, crossing impacts, possible waits, recommendation rationale, and crossing-detail
links. Also verify no-route and incomplete-estimate states.

### Tests for User Story 3

- [X] T027 [US3] Write route-model, recommendation, and journey-repository tests in
  `mobile/test/features/journey/domain/route_recommender_test.dart` and
  `mobile/test/features/journey/data/mock_journey_repository_test.dart`; acceptance:
  tests cover shortest total time including possible waits, distance tie-breaks,
  missing estimates, no routes, and ordered crossing links.

### Implementation for User Story 3

- [X] T028 [US3] Implement `Route` and `RouteCrossingImpact` models plus route
  recommendation logic in `mobile/lib/features/journey/domain/models/route.dart` and
  `mobile/lib/features/journey/domain/route_recommender.dart`; cite
  `specs/001-crossing-explorer/data-model.md` for `Route.id`, `.originLabel`,
  `.destinationLabel`, `.path`, `.distanceMeters`, `.estimatedTravelSeconds`,
  `.crossingImpacts`, `.isRecommended`, `.recommendationReason`, and
  `RouteCrossingImpact.crossingId`, `.predictedWait`, `.displayOrder`; acceptance:
  the recommendation follows the spec's total-time rule and never treats missing wait
  data as zero.
- [X] T029 [US3] Add sample route fixtures and mock journey repository in
  `mobile/assets/mock/routes.json` and
  `mobile/lib/features/journey/data/mock_journey_repository.dart`; acceptance:
  valid, empty, and incomplete results are explicit, route geometry is local
  illustration only, and the repository makes no network calls.
- [X] T030 [US3] Write journey-screen widget tests in
  `mobile/test/features/journey/presentation/journey_screen_test.dart`; acceptance:
  tests cover origin/destination entry, loading, route list, crossing impacts, wait
  unavailable labels, recommendation rationale, no-results/error, and route-crossing
  selection.
- [X] T031 [US3] Implement route cards, local route-map presentation, and journey
  screen state in `mobile/lib/features/journey/presentation/widgets/route_card.dart`,
  `mobile/lib/features/journey/presentation/widgets/mock_route_map.dart`,
  `mobile/lib/features/journey/presentation/journey_view_model.dart`, and
  `mobile/lib/features/journey/presentation/journey_screen.dart`; acceptance: multiple
  routes are comparable, the recommended option and reason are distinct, and selecting
  a crossing emits its stable ID.

**Checkpoint**: A commuter can compare deterministic sample routes and inspect their
crossing impacts without any live routing service.

---

## Phase 6: Polish and Cross-Cutting Validation

**Purpose**: Connect all screens, verify end-to-end navigation and accessibility, and
bring the run guide in line with the implemented mobile project.

- [ ] T032 Wire Explore, details, and journey destinations through the app composition
  root in `mobile/lib/app/gatewise_app.dart` and
  `mobile/lib/app/app_navigator.dart`; acceptance: search/map/recent/notice links open
  the exact crossing, Explore opens Journey, and route impacts open the selected
  crossing.
- [ ] T033 Add navigation integration tests in
  `mobile/integration_test/gatewise_navigation_test.dart`; acceptance: Explore →
  details → back, Explore → Journey, and route → matching crossing-details flows pass
  using mock repositories.
- [X] T034 Add responsive and accessibility widget tests in
  `mobile/test/responsive_accessibility_test.dart`; acceptance: all three screens fit
  representative narrow Android viewports, remain usable at increased text scale,
  expose semantic labels, and do not rely on color alone.
- [ ] T035 Update `specs/001-crossing-explorer/quickstart.md` to match actual app
  commands and run formatting, analyzer, unit/widget, and integration tests from
  `mobile/`; acceptance: documented commands run successfully and the app works without
  backend credentials or external railway/map APIs.
- [ ] T036 Conduct the first-time usability validation in
  `specs/001-crossing-explorer/quickstart.md`; acceptance: 10 first-time participants
  attempt crossing discovery, predicted-versus-confirmed status understanding, and
  return navigation; at least 9 participants complete the tasks without assistance,
  and the participant count, task outcomes, and any findings are documented.

## Dependencies and Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: T001 → T002–T004; the Flutter scaffold precedes SDK, plugin,
  and asset configuration.
- **Foundational (Phase 2)**: Depends on Setup. T005 and T008 are independent after
  Setup; theme tests follow T005, app shell follows the theme, and badge tests follow
  the status model. Complete T010 before story work.
- **User Story 1 (Phase 3)**: Depends on the Foundation. T012 and T013 can proceed in
  parallel after T011; repository, location, reusable Explore widgets, and screen work
  then follow their model/data prerequisites.
- **User Story 2 (Phase 4)**: Depends on Foundation and the crossing/station model and
  repository from US1. Domain tests precede status logic; detail widgets and screen
  depend on the models and mock detail repository.
- **User Story 3 (Phase 5)**: Depends on Foundation and shared crossing identities
  from US1. Route tests precede route logic and data; the route-to-details interaction
  is finalized after US2.
- **Polish (Phase 6)**: Depends on all three screen stories.

### Dependency Graph

```text
Setup → Foundation → US1 → US2 ─┐
                      └──→ US3 ─┴→ Polish
```

US2 and US3 can be implemented in parallel after US1. Only the final route-to-details
navigation integration waits for both stories.

### User Story Dependencies

- **US1 (P1)**: Can begin after Phase 2; establishes the crossing identity and mock
  Explore data used by the other stories.
- **US2 (P1)**: Depends on US1 crossing/station identity and lookup; it remains
  independently testable with its own status/train fixtures.
- **US3 (P2)**: Depends on US1 crossing identity; its standalone route comparison is
  testable with route fixtures. Route-to-details navigation is integrated after US2.

### Parallel Opportunities

- After T001, SDK pin/lint configuration, plugin permission setup, and font asset setup
  affect separate files and can be scheduled in parallel.
- After T011, T012 and T013 affect separate model files and can be implemented in
  parallel.
- After the required US1 models exist, the location-provider test (T015) and reusable
  card/map widgets (T017) can proceed independently.
- After the US2 domain tests (T020), T021 and T022 affect separate model/logic files
  and can proceed in parallel; the details repository then consumes both.
- Within each story, keep test tasks ahead of the implementation tasks they validate.

## Parallel Execution Examples

### User Story 1

After T011 is complete:

```text
Task: T012 - Create Crossing, GeoPoint, and Station models.
Task: T013 - Create LocationFix, ClosureNotice, and RecentCrossing models.
```

After T012–T013, the location adapter tests and reusable card/map work can proceed in
parallel, then integrate with repository and Explore-screen state.

### User Story 2

After T020 is complete:

```text
Task: T021 - Implement train/duration models and status resolver.
Task: T022 - Implement alternative-route suggestion and mock-subscription models.
```

After both are complete, implement the detail repository and screen.

### User Story 3

After T027 is complete, model/recommendation logic (T028) precedes the mock route
repository (T029); the Journey screen and its widget tests are separate from details
screen implementation until final route-to-details integration.

## Implementation Strategy

### MVP First

1. Complete Setup and Foundational phases.
2. Complete **US1** and validate its independent test criteria: partial search,
   unique crossing selection, nearby permission failure, recent/notice links, and
   journey entry point.
3. Stop and validate the Explore increment before adding status and route features.

### Incremental Delivery

1. Setup + Foundation → runnable themed app and shared primitives.
2. US1 → crossing discovery demo using local sample data.
3. US2 → honest status/train details with stale and unavailable handling.
4. US3 → journey comparison with sample waits and rationale.
5. Polish → full navigation, accessibility, responsive checks, quickstart
   validation, and first-time usability validation.

## Notes

- Source-of-truth story priorities and acceptance behavior are in `spec.md`; model
  field constraints are in `data-model.md`; implementation boundaries are in
  `contracts/mobile-data-boundaries.md`.
- The location plugin is for explicit foreground location only. No coordinates,
  subscription state, or recent history are persisted.
- Normal app fixtures must not claim telemetry-confirmed closure. The telemetry
  fixture is test-only and visibly named as simulated.
- Every implementation task has a concrete path and acceptance condition. All task
  checkboxes use sequential IDs; only user-story tasks carry story labels.
