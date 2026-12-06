import 'package:flutter/material.dart';

import '../core/design_system/app_theme.dart';
import '../core/location/geolocator_location_provider.dart';
import '../features/crossing_details/data/mock_crossing_details_repository.dart';
import '../features/crossing_details/presentation/crossing_details_screen.dart';
import '../features/crossing_details/presentation/crossing_details_view_model.dart';
import '../features/explore/data/mock_explore_repository.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/explore/presentation/explore_view_model.dart';
import '../features/journey/data/mock_journey_repository.dart';
import '../features/journey/presentation/journey_screen.dart';
import '../features/journey/presentation/journey_view_model.dart';
import 'app_navigator.dart';

class GateWiseApp extends StatefulWidget {
  const GateWiseApp({super.key});

  @override
  State<GateWiseApp> createState() => _GateWiseAppState();
}

class _GateWiseAppState extends State<GateWiseApp> {
  late final MockExploreRepository _exploreRepository;
  late final MockJourneyRepository _journeyRepository;
  late final GeolocatorLocationProvider _locationProvider;
  late final ExploreViewModel _exploreViewModel;

  @override
  void initState() {
    super.initState();
    _exploreRepository = MockExploreRepository();
    _journeyRepository = MockJourneyRepository();
    _locationProvider = GeolocatorLocationProvider();
    _exploreViewModel = ExploreViewModel(
      repository: _exploreRepository,
      locationProvider: _locationProvider,
    );
  }

  @override
  void dispose() {
    _exploreViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GateWise',
      theme: AppTheme.light,
      home: Builder(
        builder: (navigatorContext) => ExploreScreen(
          viewModel: _exploreViewModel,
          onCrossingSelected: (id) => _openCrossing(navigatorContext, id),
          onJourneySelected: () => _openJourney(navigatorContext),
        ),
      ),
    );
  }

  Future<void> _openCrossing(
    BuildContext navigatorContext,
    String crossingId,
  ) async {
    final viewModel = CrossingDetailsViewModel(
      crossingId: crossingId,
      repository: MockCrossingDetailsRepository(
        exploreRepository: _exploreRepository,
      ),
    );
    await AppNavigator.push<void>(
      navigatorContext,
      CrossingDetailsScreen(
        viewModel: viewModel,
        onJourneySelected: () => _openJourney(navigatorContext),
      ),
    );
    viewModel.dispose();
  }

  Future<void> _openJourney(BuildContext navigatorContext) async {
    final viewModel = JourneyViewModel(repository: _journeyRepository);
    await AppNavigator.push<void>(
      navigatorContext,
      JourneyScreen(
        viewModel: viewModel,
        exploreRepository: _exploreRepository,
        onCrossingSelected: (id) => _openCrossing(navigatorContext, id),
      ),
    );
    viewModel.dispose();
  }
}
