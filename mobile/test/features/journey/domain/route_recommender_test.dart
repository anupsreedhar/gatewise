import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/core/domain/duration_range.dart';
import 'package:gatewise/features/journey/domain/models/route.dart';
import 'package:gatewise/features/journey/domain/route_recommender.dart';

void main() {
  const recommender = RouteRecommender();

  test(
    'ranks total travel time including waits and breaks ties by distance',
    () {
      final result = recommender.recommend([
        _route(
          'slower',
          travel: 800,
          distance: 4000,
          wait: const DurationRange(minimumSeconds: 100, maximumSeconds: 120),
        ),
        _route(
          'winner',
          travel: 850,
          distance: 3000,
          wait: const DurationRange(minimumSeconds: 50, maximumSeconds: 60),
        ),
      ]);

      expect(result.singleWhere((route) => route.isRecommended).id, 'winner');
      expect(
        result.singleWhere((route) => route.isRecommended).recommendationReason,
        isNotEmpty,
      );
    },
  );

  test('does not rank incomplete estimates as zero waiting', () {
    final result = recommender.recommend([
      _route(
        'known',
        travel: 800,
        distance: 4000,
        wait: const DurationRange(minimumSeconds: 100, maximumSeconds: 120),
      ),
      _route('unknown', travel: 500, distance: 2000, wait: null),
    ]);

    expect(result.any((route) => route.isRecommended), isFalse);
  });
}

Route _route(
  String id, {
  required int travel,
  required double distance,
  required DurationRange? wait,
}) => Route(
  id: id,
  originLabel: 'A',
  destinationLabel: 'B',
  estimatedTravelSeconds: travel,
  distanceMeters: distance,
  crossingImpacts: [
    RouteCrossingImpact(
      crossingId: 'crossing-1',
      displayOrder: 0,
      predictedWait: wait,
    ),
  ],
);
