# Mobile UI and Mock-Data Boundaries

## Scope

This is an internal mobile contract for the mock-data prototype. It is not a REST API,
does not define endpoints, and does not authorize network access. The Java backend,
RailRadar, and OpenStreetMap integrations remain out of scope.

## Repository Responsibilities

### Crossing Repository

- Return crossings for the Explore map and recent list.
- Search crossing names by case-insensitive partial match and return stable IDs.
- Return one crossing by stable ID.
- Return in-app predicted closure notices associated with known crossing IDs.
- Return nearby crossings for an ephemeral `LocationFix` when available; otherwise
  surface an unavailable-location state without suppressing manual search or map
  exploration.

### Foreground Location Provider

- Request location only after the commuter explicitly chooses Nearby.
- Return an ephemeral fix or explicit denied/service-unavailable result.
- Never request background tracking, persist coordinates, or send coordinates to a
  remote service.
- Allow the provider to be replaced with a fake in widget and integration tests.

### Journey Repository

- Return mock route alternatives for an origin/destination pair.
- Include ordered crossing impacts and optional wait/travel estimates.
- Mark one recommendation when comparable route data is sufficient; include a plain
  language reason.
- Return an explicit no-results or unavailable result rather than fabricated zeroes.
- Return mock alternative-route suggestions for a crossing-details view, including the
  target route and an optional estimated time saved.

### Recent-Crossing and Mock-Subscription State

- Record opened crossings by stable ID, deduplicated and ordered newest first, capped at
  five.
- Toggle a crossing's mock subscription in memory.
- Do not persist the toggle or deliver any notification.

## Screen and Navigation Contract

1. Explore is the application entry screen.
2. Search results, map markers, recent items, notices, and route crossing links identify
   crossings by stable ID and open that exact crossing's details.
3. Details provides a back path to the previous screen and displays prediction evidence
   and update freshness. It may show a mock wait estimate and alternative-route
   suggestion when those values exist.
4. Explore opens Journey Comparison from its journey entry point.
5. A selected route can open any crossing listed in its ordered impacts.
6. Loading, empty, unavailable, and error states remain explicit; they never substitute
   fabricated crossing, train, or wait data.

## Status and Freshness Invariants

- Status labels are limited to `OPEN`, `APPROACHING`, `CLOSING`, `CLOSED`, and `UNKNOWN`.
- `CLOSED` requires `TELEMETRY_CONFIRMED` evidence; predictions cannot assert closure.
- Missing timestamps or data older than two minutes resolve to visible `UNKNOWN`.
- A sample fixture simulating telemetry is visibly identified as simulated/test data.
- Status meaning is conveyed through text/icon and not color alone.

## Future Adaptation Boundary

Future REST-backed repository implementations may replace the local JSON repositories
without changing screen behavior or domain invariants. API endpoints and payload
versioning require a separate backend/API design and are intentionally not specified
here.
