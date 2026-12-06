import '../../../../core/domain/crossing_status.dart';
import '../../../../core/domain/duration_range.dart';

class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude})
    : assert(latitude >= -90 && latitude <= 90),
      assert(longitude >= -180 && longitude <= 180);

  final double latitude;
  final double longitude;

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );
}

class Crossing {
  const Crossing({
    required this.id,
    required this.name,
    required this.stationIds,
    required this.trainObservationIds,
    this.location,
    this.statusSnapshot,
    this.predictedWait,
    this.updatedAt,
  });

  final String id;
  final String name;
  final GeoPoint? location;
  final List<String> stationIds;
  final CrossingStatusSnapshot? statusSnapshot;
  final List<String> trainObservationIds;
  final DurationRange? predictedWait;
  final DateTime? updatedAt;

  factory Crossing.fromJson(Map<String, dynamic> json) => Crossing(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] == null
        ? null
        : GeoPoint.fromJson(json['location'] as Map<String, dynamic>),
    stationIds: List<String>.from(json['stationIds'] as List? ?? const []),
    statusSnapshot: json['statusSnapshot'] == null
        ? null
        : CrossingStatusSnapshot.fromJson(
            json['statusSnapshot'] as Map<String, dynamic>,
          ),
    trainObservationIds: List<String>.from(
      json['trainObservationIds'] as List? ?? const [],
    ),
    predictedWait: json['predictedWait'] == null
        ? null
        : DurationRange.fromJson(json['predictedWait'] as Map<String, dynamic>),
    updatedAt: json['updatedAt'] == null
        ? null
        : DateTime.parse(json['updatedAt'] as String),
  );
}
