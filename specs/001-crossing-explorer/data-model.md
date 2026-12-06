# Data Model: GateWise Crossing Explorer

This model supports the mock-data mobile UI only. It does not define a database schema,
network endpoint, live prediction engine, or gate telemetry integration.

## Entities

### Crossing

Represents one uniquely selectable railway level crossing.

| Field | Type | Rules |
|---|---|---|
| `id` | string | Required, stable, unique; used by search, recents, notices, routes, and navigation |
| `name` | string | Required, non-empty display name |
| `location` | `GeoPoint?` | Nullable for incomplete mock records |
| `stationIds` | list of string | Zero or more associated stations |
| `statusSnapshot` | `CrossingStatusSnapshot?` | Missing snapshot resolves to UNKNOWN |
| `trainObservationIds` | list of string | May be empty; resolves to observations for this crossing |
| `predictedWait` | `DurationRange?` | Nullable; never show an absent value as zero |
| `updatedAt` | timestamp? | Nullable; absent or stale status must not be shown as current |

### GeoPoint

| Field | Type | Rules |
|---|---|---|
| `latitude` | number | Between -90 and 90 degrees |
| `longitude` | number | Between -180 and 180 degrees |

### LocationFix

An ephemeral device location used only for the user-triggered nearby-crossing lookup.

| Field | Type | Rules |
|---|---|---|
| `point` | `GeoPoint` | Required for a successful nearby query |
| `accuracyMeters` | number? | Optional, non-negative |
| `capturedAt` | timestamp | Required; used only for the current lookup |

Location permission denied, service disabled, or unavailable is represented as an
explicit lookup state, not as an invented location. Do not retain the fix after the
nearby results are calculated.

### Station

Represents a railway station associated with one or more crossings.

| Field | Type | Rules |
|---|---|---|
| `id` | string | Required, stable, unique |
| `name` | string | Required, non-empty |
| `location` | `GeoPoint?` | Optional if sample data lacks a coordinate |

Crossings reference stations by `stationIds`; the UI may show station names when the
referenced station is available and must remain usable when no station is associated.

### TrainObservation

Represents a sample of one train's movement relevant to a crossing.

| Field | Type | Rules |
|---|---|---|
| `trainId` | string | Required, stable within the fixture set |
| `crossingId` | string | Required; must reference a known crossing |
| `number` | string? | Optional; omit when unavailable |
| `name` | string? | Optional; omit when unavailable |
| `direction` | string? | Optional display label; do not assume one compass direction |
| `distanceMeters` | number? | Optional, non-negative |
| `arrivalInSeconds` | integer? | Optional, non-negative |
| `updatedAt` | timestamp? | Required to assess freshness; absent means not current |

Each train observation is evaluated independently for freshness. Missing estimates are
shown as unavailable, never as zero.

### CrossingStatusSnapshot

| Field | Type | Rules |
|---|---|---|
| `status` | enum | `OPEN`, `APPROACHING`, `CLOSING`, `CLOSED`, `UNKNOWN` |
| `evidence` | enum | `PREDICTED` or `TELEMETRY_CONFIRMED` |
| `updatedAt` | timestamp? | More than two minutes old is stale |
| `explanation` | string? | Optional plain-language reason for the displayed status |

Validation and display rules:

- `CLOSED` is valid only when evidence is `TELEMETRY_CONFIRMED`; train position alone
  cannot produce this state.
- No live telemetry is available in this feature. A test fixture that simulates
  telemetry must be clearly marked as sample/test data in the UI and test name; it must
  not be represented as a live observation.
- If the timestamp is absent or older than two minutes, display `UNKNOWN` and a stale
  or unavailable message; preserve the last-updated time when present.
- Predicted states are labeled as predictions, and status is conveyed by text/icon as
  well as color.

### DurationRange

| Field | Type | Rules |
|---|---|---|
| `minimumSeconds` | integer | Non-negative |
| `maximumSeconds` | integer | Must be greater than or equal to minimum |

Used for possible crossing wait estimates when a range is available.

### Route

Represents one mock route alternative between a selected origin and destination.

| Field | Type | Rules |
|---|---|---|
| `id` | string | Required, stable, unique among route results |
| `originLabel` | string | Required |
| `destinationLabel` | string | Required |
| `path` | list of `GeoPoint` | Optional local illustrative map geometry |
| `distanceMeters` | number? | Optional, non-negative; used as recommendation tie-breaker |
| `estimatedTravelSeconds` | integer? | Optional, non-negative |
| `crossingImpacts` | list of `RouteCrossingImpact` | Zero or more |
| `isRecommended` | boolean | Exactly one route is recommended when alternatives exist |
| `recommendationReason` | string? | Required when a recommendation is shown |

Recommendation order follows the feature assumption: shortest estimated total time,
including possible crossing waits; shorter distance breaks ties. If data is incomplete,
the reason and estimates must be identified as unavailable rather than fabricated.

### RouteCrossingImpact

Associates a crossing with a route.

| Field | Type | Rules |
|---|---|---|
| `crossingId` | string | Must reference a known crossing |
| `predictedWait` | `DurationRange?` | Null means unavailable, not zero |
| `displayOrder` | integer | Non-negative ordering along the route |

### AlternativeRouteSuggestion

Provides a mock alternative from a crossing-details screen.

| Field | Type | Rules |
|---|---|---|
| `id` | string | Required, stable, unique |
| `crossingId` | string | Must reference the crossing whose details show the suggestion |
| `routeId` | string | Must reference an available `Route` |
| `estimatedTimeSavedSeconds` | integer? | Optional, non-negative |
| `reason` | string | Required, plain-language recommendation basis |

The suggestion is sample information, not a live routing result.

### ClosureNotice

| Field | Type | Rules |
|---|---|---|
| `id` | string | Required, stable, unique |
| `crossingId` | string | Must reference a known crossing |
| `message` | string | Required and clearly described as predicted |
| `createdAt` | timestamp | Required for display ordering |

Notices are in-app only. No push notification or delivery service is part of the feature.

### RecentCrossing

| Field | Type | Rules |
|---|---|---|
| `crossingId` | string | Must reference a known crossing |
| `viewedAt` | timestamp | Required; order descending |

Keep at most five unique crossing IDs in transient prototype state.

### MockSubscription

| Field | Type | Rules |
|---|---|---|
| `crossingId` | string | Must reference a known crossing |
| `isSubscribed` | boolean | Toggles in-memory UI state only |

The toggle does not trigger alerts, push notifications, persistence, or a backend request.

## Relationships and State Flow

- A crossing references zero or more stations and zero or more train observations by ID.
- Closure notices and recent-crossing entries reference crossings by stable ID.
- A route references crossings through ordered route impacts.
- A user opening a crossing updates the transient recent list; the details screen may
  toggle the transient mock subscription for that crossing.
- Data flows from bundled mock fixtures through repository abstractions to screen
  ViewModels and widgets; UI events flow back through ViewModels/repositories.

## Mock Data Files

- `assets/mock/crossings.json`: crossing records, status snapshots, locations, and
  station references.
- `assets/mock/stations.json`: associated station labels and optional coordinates.
- `assets/mock/trains.json`: train observations for multiple directions and freshness
  states.
- `assets/mock/routes.json`: origins, destinations, route geometry, crossing impacts,
  travel estimates, and recommendation reasons.
- `assets/mock/alternative_route_suggestions.json`: crossing-linked sample route
  suggestions and optional time-saved estimates.
- `assets/mock/notices.json`: predicted in-app closure notices.

Fixtures should include healthy data, multiple trains/directions, missing fields,
timestamps just inside and outside the two-minute freshness boundary, unavailable
routes/estimates, and a clearly labeled telemetry-confirmation test fixture.
