import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/crossing_details/domain/models/train_observation.dart';

void main() {
  test('optional identity and estimate fields remain unavailable', () {
    final train = TrainObservation.fromJson({
      'trainId': 't-1',
      'crossingId': 'c-1',
      'number': null,
      'name': null,
      'direction': 'Westbound',
      'distanceMeters': null,
      'arrivalInSeconds': null,
      'updatedAt': null,
    });

    expect(train.number, isNull);
    expect(train.distanceMeters, isNull);
    expect(train.arrivalInSeconds, isNull);
    expect(train.direction, 'Westbound');
  });
}
