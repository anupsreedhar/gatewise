<!--
Sync Impact Report
Version change: uninitialized template to 1.0.0
Modified principles: initial constitution (five principles established)
Added sections: Additional Constraints; Development Workflow
Removed sections: none
Follow-up TODOs: Confirm the original ratification date and replace TODO(RATIFICATION_DATE).
-->

# GateWise Constitution

## Core Principles

### I. Clean Architecture and Separation of Concerns
GateWise MUST follow Clean Architecture principles and keep presentation, business logic,
and data access responsibilities separate. Flutter UI MUST use reusable widgets and
components. Backend services MUST use dependency injection, and REST JSON communication
MUST use dedicated data transfer objects (DTOs). The Java backend is the sole owner of
railway prediction logic; the Flutter application MUST NOT communicate directly with
RailRadar. These boundaries keep the application testable and prevent external data
providers or presentation concerns from determining domain behavior.

### II. Safe and Honest Crossing Predictions
The product MUST distinguish a predicted crossing status from a confirmed gate status.
It MUST NOT state or imply that a gate is closed unless actual gate telemetry confirms
that state. Prediction logic MUST consider trains travelling in either direction and
their live location and distance to the crossing. Missing, stale, or unavailable train
data MUST be handled safely, with uncertainty communicated rather than presented as a
confirmed status. These rules protect commuters from misleading information.

### III. Isolated Integrations and Protected Configuration
External railway data integrations MUST be isolated behind backend boundaries; Flutter
MUST access railway data only through GateWise REST APIs. Environment-specific settings
MUST be supplied through configuration, and API credentials MUST NOT be hardcoded or
committed. The system MUST use RailRadar for external railway data and OpenStreetMap
for maps. Isolation and protected configuration limit the impact of provider changes
and prevent accidental exposure of credentials.

### IV. Independently Verified Business Logic
Business logic MUST have unit tests. Database and external API integrations MUST have
integration tests. Railway prediction algorithms MUST first be validated independently
using Python, then ported into Java with behavior verified against the validated
predictions. Tests MUST cover both train directions and missing, stale, or unavailable
data, as well as the distinction between predicted and telemetry-confirmed gate status.
Independent verification makes safety-critical assumptions explicit and repeatable.

### V. Modular, Maintainable, Independently Deployable Applications
Mobile and backend applications MUST remain independently deployable. Implementations
MUST use meaningful names, favor modular and testable designs, and avoid unnecessary
complexity. Important architectural decisions MUST be documented. Changes MUST preserve
the separation of responsibilities defined by this constitution.

## Additional Constraints

- The mobile application MUST use Flutter and Dart.
- The backend MUST use Java 21 and Spring Boot.
- Persistent data MUST use PostgreSQL with PostGIS where spatial data is required.
- Client-server communication MUST use REST APIs with JSON.
- Railway data MUST be obtained from RailRadar by the backend; map presentation MUST
  use OpenStreetMap.
- API contracts MUST be represented with DTOs. External provider integrations and
  environment-specific configuration MUST remain isolated from application logic.

## Development Workflow

- Flutter UI development MUST begin with mock data so that interface work does not
  depend on live railway services.
- Prediction algorithms MUST be validated independently in Python before their
  behavior is ported into Java.
- Changes to business logic MUST include unit tests; changes to database or external
  API integration MUST include integration tests.
- Mobile and backend changes MUST be buildable, testable, and deployable independently.
- Reviews MUST check compliance with the prediction safety principles, integration
  boundaries, configuration rules, and applicable test requirements.

## Governance

This constitution governs GateWise architecture and development practices. When a
proposed change conflicts with it, the change MUST either be revised to comply or be
preceded by an approved constitution amendment. Reviews MUST assess relevant changes
for compliance and require deviations to be documented with their rationale.

Amendments MUST update this document, state their rationale, and identify affected
principles and follow-up work. Versioning follows semantic versioning: MAJOR for
backward-incompatible changes to principles, MINOR for new principles or materially
expanded requirements, and PATCH for clarifications or non-semantic wording changes.
The version and last-amended date MUST be updated with each amendment. The ratification
date records the original adoption date and MUST remain unchanged by later amendments.

**Version**: 1.0.0 | **Ratified**: TODO(RATIFICATION_DATE): confirm original adoption date | **Last Amended**: 2026-11-24
