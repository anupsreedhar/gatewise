enum CrossingStatus { open, approaching, closing, closed, unknown }

enum StatusEvidence { predicted, telemetryConfirmed }

class CrossingStatusSnapshot {
  const CrossingStatusSnapshot({
    required this.status,
    required this.evidence,
    required this.updatedAt,
    this.explanation,
  });

  final CrossingStatus status;
  final StatusEvidence evidence;
  final DateTime? updatedAt;
  final String? explanation;

  factory CrossingStatusSnapshot.fromJson(Map<String, dynamic> json) {
    final status = CrossingStatus.values.firstWhere(
      (value) => value.name.toUpperCase() == json['status'],
    );
    final evidence = StatusEvidence.values.firstWhere(
      (value) =>
          value.name
              .replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]}')
              .toUpperCase() ==
          json['evidence'],
    );
    if (status == CrossingStatus.closed &&
        evidence != StatusEvidence.telemetryConfirmed) {
      throw const FormatException(
        'CLOSED status requires telemetry-confirmed evidence.',
      );
    }
    return CrossingStatusSnapshot(
      status: status,
      evidence: evidence,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      explanation: json['explanation'] as String?,
    );
  }
}

String statusLabel(CrossingStatus status) => switch (status) {
  CrossingStatus.open => 'OPEN',
  CrossingStatus.approaching => 'APPROACHING',
  CrossingStatus.closing => 'CLOSING',
  CrossingStatus.closed => 'CLOSED',
  CrossingStatus.unknown => 'UNKNOWN',
};

String evidenceLabel(StatusEvidence evidence) => switch (evidence) {
  StatusEvidence.predicted => 'Predicted',
  StatusEvidence.telemetryConfirmed => 'Telemetry-confirmed',
};
