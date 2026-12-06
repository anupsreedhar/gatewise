import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/app/gatewise_app.dart';
import 'package:gatewise/core/design_system/app_theme.dart';
import 'package:gatewise/features/explore/data/mock_explore_repository.dart';
import 'package:gatewise/features/journey/data/mock_journey_repository.dart';
import 'package:gatewise/features/journey/presentation/journey_screen.dart';
import 'package:gatewise/features/journey/presentation/journey_view_model.dart';
import 'package:gatewise/ui/core/widgets/crossing_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Explore and details fit narrow width at increased text scale', (
    tester,
  ) async {
    _setResponsiveViewport(tester);
    await tester.pumpWidget(const GateWiseApp());
    await tester.pumpAndSettle();

    expect(find.text('Find your crossing'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'Riverside Level Crossing');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CrossingCard).first);
    await tester.pumpAndSettle();
    expect(find.text('SAMPLE DATA · NOT LIVE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'journey comparison remains usable at narrow width and large text',
    (tester) async {
      _setResponsiveViewport(tester);
      final viewModel = JourneyViewModel(repository: MockJourneyRepository());
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: JourneyScreen(
            viewModel: viewModel,
            exploreRepository: MockExploreRepository(),
            onCrossingSelected: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Compare routes'));
      await tester.pumpAndSettle();

      expect(find.text('Recommended'), findsOneWidget);
      expect(tester.takeException(), isNull);
      viewModel.dispose();
    },
  );
}

void _setResponsiveViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 720);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.4;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
