class AlternativeRouteSuggestion {
  const AlternativeRouteSuggestion({
    required this.id,
    required this.crossingId,
    required this.routeId,
    required this.reason,
    this.estimatedTimeSavedSeconds,
  });

  final String id;
  final String crossingId;
  final String routeId;
  final int? estimatedTimeSavedSeconds;
  final String reason;

  factory AlternativeRouteSuggestion.fromJson(Map<String, dynamic> json) =>
      AlternativeRouteSuggestion(
        id: json['id'] as String,
        crossingId: json['crossingId'] as String,
        routeId: json['routeId'] as String,
        estimatedTimeSavedSeconds: json['estimatedTimeSavedSeconds'] as int?,
        reason: json['reason'] as String,
      );
}
