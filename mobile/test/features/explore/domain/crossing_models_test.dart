import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/explore/domain/models/crossing.dart';

void main() {
  test('crossing parsing preserves stable identity and optional fields', () {
    final crossing = Crossing.fromJson({
      'id': 'crossing-1',
      'name': 'Riverside',
      'location': null,
      'stationIds': <String>[],
      'statusSnapshot': null,
      'trainObservationIds': <String>[],
      'predictedWait': null,
      'updatedAt': null,
    });

    expect(crossing.id, 'crossing-1');
    expect(crossing.location, isNull);
    expect(crossing.predictedWait, isNull);
  });
}
