import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/core/location/geolocator_location_provider.dart';
import 'package:gatewise/features/explore/data/mock_explore_repository.dart';
import 'package:gatewise/features/explore/presentation/explore_screen.dart';
import 'package:gatewise/features/explore/presentation/explore_view_model.dart';
import 'package:gatewise/ui/core/widgets/mock_crossing_map.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'search filters by partial name and has an explicit empty state',
    (tester) async {
      final model = ExploreViewModel(
        repository: MockExploreRepository(),
        locationProvider: GeolocatorLocationProvider(
          platform: _DeniedGeolocatorPlatform(),
        ),
      );
      String? selectedCrossingId;
      var journeyOpened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: ExploreScreen(
            viewModel: model,
            onCrossingSelected: (id) => selectedCrossingId = id,
            onJourneySelected: () => journeyOpened = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'riverside north');
      await tester.pumpAndSettle();
      expect(find.text('Riverside North Crossing'), findsOneWidget);
      expect(find.text('Riverside Level Crossing'), findsNothing);

      await tester.enterText(find.byType(TextField), 'not found');
      await tester.pumpAndSettle();
      expect(
        find.text('No crossings match that name. Try another search.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Find nearby crossings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Location is unavailable'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(MockCrossingMap), findsOneWidget);

      await tester.tap(find.byTooltip('Open Riverside Level Crossing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(selectedCrossingId, 'crossing-riverside');

      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(find.text('Recently viewed'), findsOneWidget);
      await tester.tap(
        find.textContaining('A short crossing wait is predicted'),
      );
      expect(selectedCrossingId, 'crossing-riverside');

      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare a journey'));
      expect(journeyOpened, isTrue);
      model.dispose();
    },
  );
}

class _DeniedGeolocatorPlatform extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.deniedForever;
}
