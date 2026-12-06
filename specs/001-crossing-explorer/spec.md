# Feature Specification: GateWise Crossing Explorer

**Feature Branch**: `001-crossing-explorer`

**Created**: 2026-11-24

**Status**: Draft

**Input**: User description: GateWise mobile experience for discovering crossings, reviewing predicted status and comparing journeys.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Find a Crossing (Priority: P1)

A commuter opens GateWise to find a railway crossing by name or nearby location. They can
inspect crossing markers on a map, distinguish similar search results using location
details, and open a crossing. The home screen also surfaces recently viewed crossings,
predicted closure notices, and a way to begin journey planning.

**Why this priority**: Finding the correct crossing is the primary entry point to
understanding its status and deciding whether to wait or choose another route.

**Independent Test**: With crossing sample records available, search for a partial name,
select the intended result among similarly named crossings, and verify that the map,
nearby discovery, recent list, and journey entry point are accessible.

**Acceptance Scenarios**:

1. **Given** crossing records are available, **When** a commuter enters part of a
   crossing name, **Then** matching crossings are shown and each result can be
   distinguished by its location or associated station.
2. **Given** a commuter requests nearby crossings and grants location access, **When**
   nearby results are displayed, **Then** crossings near their location are shown on the
   map and can be opened.
3. **Given** location access is denied or unavailable, **When** the commuter requests
   nearby crossings, **Then** GateWise explains that nearby results are unavailable and
   keeps search and map exploration usable.
4. **Given** a crossing has been viewed before, **When** the commuter returns to Home,
   **Then** it appears in the recently viewed list.
5. **Given** predicted closure information is available, **When** the commuter views
   Home, **Then** the notice is visibly identified as a prediction and can lead to the
   relevant crossing.
6. **Given** the commuter chooses journey planning, **When** they activate its entry
   point, **Then** the journey comparison screen opens.

---

### User Story 2 - Understand Crossing Status (Priority: P1)

A commuter opens a crossing to see where it is, associated stations, its current
predicted status, and information about trains that may reach it. The screen makes clear
when information is stale, unavailable, predicted, or confirmed by gate telemetry.

**Why this priority**: Commuters need a trustworthy, current explanation of a crossing
before deciding whether to wait.

**Independent Test**: Open sample crossings representing different statuses, multiple
train directions, missing train information, stale information, and telemetry-confirmed
closure. Check the displayed details and status wording against each sample.

**Acceptance Scenarios**:

1. **Given** a crossing is selected, **When** its details open, **Then** the crossing
   name, location, nearby stations, status, and last-updated time are visible.
2. **Given** one or more trains are approaching, **When** details are shown, **Then**
   each train's number and name, direction, estimated distance, and estimated time to
   the crossing are displayed.
3. **Given** train information is missing or unavailable, **When** details are shown,
   **Then** the status is UNKNOWN, unavailable information is explained, and no
   unsupported train estimate is displayed.
4. **Given** train information is stale, **When** details are shown, **Then** the
   commuter is told it is stale and the status is UNKNOWN rather than a current
   prediction.
5. **Given** there is no telemetry confirming gate closure, **When** a predicted status
   is shown, **Then** it is labeled as predicted and is not presented as a confirmed
   closed gate.
6. **Given** gate telemetry confirms a closure, **When** the status is shown, **Then**
   CLOSED is explicitly identified as telemetry-confirmed and distinguished from
   predicted statuses.
7. **Given** the train update is more than two minutes old, **When** crossing details
   are shown, **Then** the information is identified as stale and the status is UNKNOWN;
   information two minutes old or newer is not stale based only on age.

---

### User Story 3 - Compare Journeys (Priority: P2)

A commuter enters a source and destination, compares available routes, and considers the
crossings and possible waiting time along each route. GateWise highlights a recommended
route and explains the basis of its recommendation.

**Why this priority**: Comparing routes helps commuters avoid unnecessary waits, but
depends on the crossing information being understandable and trustworthy.

**Independent Test**: Enter a valid source and destination for which sample routes exist,
compare crossing and wait estimates, and select the highlighted route. Also test a
journey with no available route.

**Acceptance Scenarios**:

1. **Given** source and destination values are entered, **When** route results are
   available, **Then** each route shows its crossings and estimated possible waiting
   time.
2. **Given** multiple routes are available, **When** they are compared, **Then** the
   recommended route is visually distinct and its recommendation basis is stated.
3. **Given** route or crossing estimates are missing, **When** results are shown,
   **Then** unavailable estimates are identified rather than presented as zero waiting.
4. **Given** no route is available for the entered locations, **When** results are
   requested, **Then** GateWise explains that no route is available and allows the
   commuter to change the locations.
5. **Given** a route lists a crossing, **When** the commuter selects it, **Then** the
   crossing details can be opened.

### Edge Cases

- Search returns no matches, or several crossings share the same or similar names.
- Location access is denied, location cannot be determined, or there are no nearby
  crossings.
- A crossing has no associated stations or map location.
- Train data is absent, stale, internally inconsistent, or has no usable update time.
- Several trains approach from different directions, or an approaching train has no
  number, name, distance, or arrival estimate.
- Gate telemetry is absent or does not confirm closure while a train-based prediction
  indicates a possible closure.
- The route search has missing source or destination, no results, or incomplete crossing
  and waiting-time estimates.
- A map or data view is unavailable; search and any information that remains available
  must not be replaced with fabricated results.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The Home screen MUST display GateWise branding, a crossing search field,
  nearby-crossing discovery, a map with crossing locations, recently viewed crossings,
  predicted closure notices, and access to journey planning.
- **FR-002**: Search MUST match partial crossing names without requiring a full exact
  name. Search behavior MUST be case-insensitive and match text within the name.
- **FR-003**: Search results MUST distinguish crossings with similar names using
  location and, when available, associated station information. Each crossing MUST
  have a stable unique identifier for selection and navigation.
- **FR-004**: Nearby discovery MUST request or use the commuter's location only after
  they choose the nearby-crossings action. If location is unavailable or denied, the
  screen MUST explain the limitation and retain search and map exploration.
- **FR-005**: Selecting a search result, map marker, recent crossing, notice, or route
  crossing MUST open the details for that same uniquely identified crossing.
- **FR-006**: The Home screen MUST show predicted closure notices linked to the
  associated crossing within the app. The initial release MUST NOT send push
  notifications.
- **FR-007**: Recently viewed crossings MUST be ordered from most recently viewed to
  least recently viewed and MUST distinguish crossings with similar names.
- **FR-008**: Crossing details MUST display the crossing name, location, associated
  nearby stations, status, and last-updated time.
- **FR-009**: For each approaching train with available information, details MUST show
  its train number and name, direction, estimated distance to the crossing, and
  estimated time until it reaches the crossing.
- **FR-010**: The status vocabulary MUST be OPEN, APPROACHING, CLOSING, CLOSED, and
  UNKNOWN. Predicted statuses MUST be explicitly labeled as predictions.
- **FR-011**: GateWise MUST display CLOSED only when actual gate telemetry confirms
  closure, and MUST identify that status as confirmed. Train location or a prediction
  alone MUST NOT be represented as a confirmed closure.
- **FR-012**: When train information is missing or unavailable, GateWise MUST display
  UNKNOWN, explain that current train information is unavailable, and omit unsupported
  distance and arrival estimates.
- **FR-013**: When train information is stale, GateWise MUST identify it as stale,
  display UNKNOWN rather than a current prediction, and show its last-updated time when
  available.
- **FR-014**: GateWise MUST treat train information more than two minutes old as stale.
- **FR-015**: The details screen MUST support displaying multiple approaching trains,
  including trains travelling in either direction, without implying a train is absent
  solely because it travels in the opposite direction.
- **FR-016**: The journey screen MUST allow the commuter to enter a source and
  destination and request route comparisons.
- **FR-017**: Each available route MUST identify its railway crossings and show an
  estimated possible waiting time, or clearly state when that estimate is unavailable.
- **FR-018**: When alternative routes exist, GateWise MUST compare them and visibly
  highlight one recommended route with its recommendation basis.
- **FR-019**: GateWise MUST provide useful empty and error states for unmatched search,
  unavailable location, unavailable train data, and unavailable routes without
  presenting fabricated information.
- **FR-020**: The three primary screens MUST be navigable, and a crossing selected from
  another screen MUST open the matching crossing details.
- **FR-021**: The initial delivery MUST use sample data only and MUST NOT depend on a
  live railway data feed or backend service.
- **FR-022**: The mobile experience MUST use teal, white, and orange as its primary
  colors and remain usable on Android mobile screen sizes.
- **FR-023**: The visual presentation MUST follow the written requirements and the
  specified teal, white, and orange palette. No additional reference-design asset is
  required for this specification.

### Key Entities

- **Crossing**: A uniquely identified railway level crossing with a name, location,
  associated stations, and status information.
- **Station**: A railway station associated with a crossing, including its name and
  location information used to distinguish crossings.
- **Train observation**: Information about a train relevant to a crossing, including
  train identity, direction, location or distance, estimated arrival time, and update
  time.
- **Gate confirmation**: Evidence from actual gate telemetry that confirms the gate's
  physical status; distinct from train-based predictions.
- **Route**: A candidate journey between a source and destination, including crossings,
  estimated journey information, possible waiting time, and recommendation status.
- **Closure notice**: A notice about a crossing's predicted closure, associated with
  that crossing and identified as a prediction.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In test scenarios, commuters can find a crossing using a partial name and
  select the intended result in 100% of cases, including cases with similar names.
- **SC-002**: All three primary screens are reachable through their intended navigation
  paths, and every crossing link opens the matching crossing in 100% of navigation
  scenarios.
- **SC-003**: In all test samples with missing or stale train information, GateWise
  displays UNKNOWN and does not display an unsupported train estimate.
- **SC-004**: In all test samples without closure-confirming telemetry, GateWise does
  not present CLOSED as a confirmed status; samples with confirming telemetry identify
  CLOSED as confirmed.
- **SC-005**: At least 9 of 10 first-time usability-test participants can find a
  crossing, understand whether its status is predicted or confirmed, and return to the
  Home screen without assistance.
- **SC-006**: On representative Android mobile screen sizes, all primary actions and
  status information remain readable and usable without horizontal scrolling.
- **SC-007**: In route-comparison test scenarios, 100% of available alternatives show
  their crossings and either an estimated waiting time or a clear unavailable-estimate
  message.
- **SC-008**: Data more than two minutes old is identified as stale in 100% of test
  samples, while data two minutes old or newer is not labeled stale based only on age.

## Assumptions

- The initial delivery is a mobile UI using preloaded sample data only; backend
  integration and live railway data are out of scope. Future service integration is
  anticipated.
- The map and crossing records in the initial delivery are provided by sample data;
  no live location, train, or gate service is required.
- A request for nearby crossings is an explicit user action. If location access is
  denied, manual search and map exploration remain available.
- Search is case-insensitive, matches text anywhere in the crossing name, and shows
  the most relevant matches first.
- The recent list contains up to five crossings and is ordered by most recently viewed.
- The recommended route is the route with the shortest estimated total journey time,
  including possible crossing wait; ties are broken by shorter route distance.
- Route results and waiting-time estimates are illustrative sample values, not
  guarantees of actual journey time.
- No separate reference-design asset is required; the written requirements and teal,
  white, and orange palette are the complete visual guidance for this specification.
