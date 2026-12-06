import 'dart:math' as math;

import '../domain/models/crossing.dart';
import 'mock_explore_repository.dart';

class NearbyCrossingLookup {
  const NearbyCrossingLookup({
    required this.repository,
    this.radiusMeters = 10000,
  });

  final MockExploreRepository repository;
  final double radiusMeters;

  Future<List<Crossing>> findNearby(double latitude, double longitude) async {
    final crossings = await repository.getCrossings();
    final nearby = crossings.where((crossing) {
      final point = crossing.location;
      return point != null &&
          _distanceMeters(
                latitude,
                longitude,
                point.latitude,
                point.longitude,
              ) <=
              radiusMeters;
    }).toList();
    nearby.sort(
      (a, b) =>
          _distanceMeters(
            latitude,
            longitude,
            a.location!.latitude,
            a.location!.longitude,
          ).compareTo(
            _distanceMeters(
              latitude,
              longitude,
              b.location!.latitude,
              b.location!.longitude,
            ),
          ),
    );
    return nearby;
  }

  double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000.0;
    final dLat = _radians(lat2 - lat1);
    final dLon = _radians(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_radians(lat1)) *
            math.cos(_radians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(a.toDouble()));
  }

  double _radians(double degrees) => degrees * math.pi / 180;
}
