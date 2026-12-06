import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/journey/data/mock_journey_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('returns ranked alternatives for matching sample locations', () async {
    final routes = await MockJourneyRepository().findRoutes(
      'Central Station',
      'Riverside Market',
    );

    expect(routes, hasLength(2));
    expect(routes.where((route) => route.isRecommended), hasLength(1));
    expect(
      routes.firstWhere((route) => route.isRecommended).id,
      'route-riverside-fast',
    );
  });

  test('returns no routes when locations do not match sample data', () async {
    final routes = await MockJourneyRepository().findRoutes(
      'Nowhere',
      'Somewhere',
    );

    expect(routes, isEmpty);
  });
}
