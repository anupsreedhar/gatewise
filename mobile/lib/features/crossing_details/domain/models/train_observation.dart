class TrainObservation {
  const TrainObservation({
    required this.trainId,
    required this.crossingId,
    required this.updatedAt,
    this.number,
    this.name,
    this.direction,
    this.distanceMeters,
    this.arrivalInSeconds,
  }) : assert(distanceMeters == null || distanceMeters >= 0),
       assert(arrivalInSeconds == null || arrivalInSeconds >= 0);

  final String trainId;
  final String crossingId;
  final String? number;
  final String? name;
  final String? direction;
  final double? distanceMeters;
  final int? arrivalInSeconds;
  final DateTime? updatedAt;

  factory TrainObservation.fromJson(Map<String, dynamic> json) =>
      TrainObservation(
        trainId: json['trainId'] as String,
        crossingId: json['crossingId'] as String,
        number: json['number'] as String?,
        name: json['name'] as String?,
        direction: json['direction'] as String?,
        distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
        arrivalInSeconds: json['arrivalInSeconds'] as int?,
        updatedAt: json['updatedAt'] == null
            ? null
            : DateTime.parse(json['updatedAt'] as String),
      );
}
