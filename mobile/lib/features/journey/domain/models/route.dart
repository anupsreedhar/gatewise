import '../../../../core/domain/duration_range.dart';
import '../../../explore/domain/models/crossing.dart';

class RouteCrossingImpact {
  const RouteCrossingImpact({
    required this.crossingId,
    required this.displayOrder,
    this.predictedWait,
  });

  final String crossingId;
  final DurationRange? predictedWait;
  final int displayOrder;

  factory RouteCrossingImpact.fromJson(Map<String, dynamic> json) =>
      RouteCrossingImpact(
        crossingId: json['crossingId'] as String,
        displayOrder: json['displayOrder'] as int,
        predictedWait: json['predictedWait'] == null
            ? null
            : DurationRange.fromJson(
                json['predictedWait'] as Map<String, dynamic>,
              ),
      );
}

class Route {
  const Route({
    required this.id,
    required this.originLabel,
    required this.destinationLabel,
    required this.crossingImpacts,
    this.path = const [],
    this.distanceMeters,
    this.estimatedTravelSeconds,
    this.isRecommended = false,
    this.recommendationReason,
  });

  final String id;
  final String originLabel;
  final String destinationLabel;
  final List<GeoPoint> path;
  final double? distanceMeters;
  final int? estimatedTravelSeconds;
  final List<RouteCrossingImpact> crossingImpacts;
  final bool isRecommended;
  final String? recommendationReason;

  factory Route.fromJson(Map<String, dynamic> json) => Route(
    id: json['id'] as String,
    originLabel: json['originLabel'] as String,
    destinationLabel: json['destinationLabel'] as String,
    path: (json['path'] as List? ?? const [])
        .map((point) => GeoPoint.fromJson(point as Map<String, dynamic>))
        .toList(),
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    estimatedTravelSeconds: json['estimatedTravelSeconds'] as int?,
    crossingImpacts: (json['crossingImpacts'] as List? ?? const [])
        .map(
          (impact) =>
              RouteCrossingImpact.fromJson(impact as Map<String, dynamic>),
        )
        .toList(),
    isRecommended: json['isRecommended'] as bool? ?? false,
    recommendationReason: json['recommendationReason'] as String?,
  );
}
