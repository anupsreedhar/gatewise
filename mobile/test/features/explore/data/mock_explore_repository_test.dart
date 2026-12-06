import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/explore/data/mock_explore_repository.dart';
import 'package:gatewise/features/explore/data/nearby_crossing_lookup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockExploreRepository', () {
    late MockExploreRepository repository;

    setUp(() {
      repository = MockExploreRepository();
    });

    test('search is case-insensitive partial match with unique IDs', () async {
      final matches = await repository.searchCrossings('RIVERSIDE');

      expect(matches.map((item) => item.id), [
        'crossing-riverside',
        'crossing-riverside-north',
      ]);
      expect(await repository.searchCrossings('not a crossing'), isEmpty);
    });

    test('returns notices linked to stable crossing IDs', () async {
      final notices = await repository.getNotices();

      expect(notices, isNotEmpty);
      expect(notices.first.crossingId, 'crossing-riverside');
    });

    test(
      'nearby lookup uses local coordinates and handles no nearby records',
      () async {
        final lookup = NearbyCrossingLookup(repository: repository);

        expect(await lookup.findNearby(12.9718, 77.5948), isNotEmpty);
        expect(await lookup.findNearby(0, 0), isEmpty);
      },
    );

    test('recents are unique, newest first, and capped at five', () async {
      final time = DateTime.utc(2026, 11, 28);
      repository
        ..recordViewed('crossing-riverside', viewedAt: time)
        ..recordViewed(
          'crossing-riverside-north',
          viewedAt: time.add(const Duration(seconds: 1)),
        )
        ..recordViewed(
          'crossing-riverside',
          viewedAt: time.add(const Duration(seconds: 2)),
        )
        ..recordViewed('crossing-hillview')
        ..recordViewed('missing-id')
        ..recordViewed('crossing-riverside')
        ..recordViewed('crossing-riverside-north');
      final recent = await repository.getRecentCrossings();

      expect(recent.map((item) => item.id), [
        'crossing-riverside-north',
        'crossing-riverside',
        'crossing-hillview',
      ]);
    });
  });
}
