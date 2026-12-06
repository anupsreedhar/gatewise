import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/explore/data/mock_explore_repository.dart';
import 'package:gatewise/features/journey/data/mock_journey_repository.dart';
import 'package:gatewise/features/journey/domain/models/route.dart' as journey;
import 'package:gatewise/features/journey/presentation/journey_screen.dart';
import 'package:gatewise/features/journey/presentation/journey_view_model.dart';
import 'package:gatewise/features/journey/presentation/widgets/route_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'journey comparison presents recommended route and crossing links',
    (tester) async {
      final model = JourneyViewModel(repository: MockJourneyRepository());
      String? selectedId;
      await tester.pumpWidget(
        MaterialApp(
          home: JourneyScreen(
            viewModel: model,
            exploreRepository: MockExploreRepository(),
            onCrossingSelected: (id) => selectedId = id,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare routes'));
      await tester.pumpAndSettle();

      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Possible wait: 2 min 0s–4 min 0s'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Riverside Level Crossing'));
      expect(selectedId, 'crossing-riverside');
      model.dispose();
    },
  );

  testWidgets('labels a missing crossing wait as unavailable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RouteCard(
            route: const journey.Route(
              id: 'route-unavailable',
              originLabel: 'A',
              destinationLabel: 'B',
              estimatedTravelSeconds: 300,
              distanceMeters: 1000,
              crossingImpacts: [
                journey.RouteCrossingImpact(
                  crossingId: 'crossing-1',
                  displayOrder: 0,
                ),
              ],
            ),
            crossingNameFor: (_) => 'Sample crossing',
            onCrossingSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Possible wait estimate unavailable'), findsOneWidget);
  });
}
