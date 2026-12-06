import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/crossing_details/data/mock_crossing_details_repository.dart';
import 'package:gatewise/features/crossing_details/presentation/crossing_details_screen.dart';
import 'package:gatewise/features/crossing_details/presentation/crossing_details_view_model.dart';
import 'package:gatewise/features/explore/data/mock_explore_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('details identify sample prediction and available train data', (
    tester,
  ) async {
    final explore = MockExploreRepository();
    final model = CrossingDetailsViewModel(
      crossingId: 'crossing-riverside',
      repository: MockCrossingDetailsRepository(exploreRepository: explore),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CrossingDetailsScreen(viewModel: model, onJourneySelected: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Riverside Level Crossing'), findsOneWidget);
    expect(find.textContaining('APPROACHING · Predicted'), findsOneWidget);
    expect(find.textContaining('12627'), findsOneWidget);
    expect(find.textContaining('16591'), findsOneWidget);
    expect(find.text('SAMPLE DATA · NOT LIVE'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notify me (sample toggle)'));
    await tester.pumpAndSettle();
    expect(find.text('Sample subscription on'), findsOneWidget);
    model.dispose();
  });
}
