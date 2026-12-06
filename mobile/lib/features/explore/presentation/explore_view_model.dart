import 'package:flutter/foundation.dart';

import '../../../core/location/geolocator_location_provider.dart';
import '../data/mock_explore_repository.dart';
import '../data/nearby_crossing_lookup.dart';
import '../domain/models/closure_notice.dart';
import '../domain/models/crossing.dart';
import '../domain/models/location_fix.dart';
import '../domain/models/station.dart';

enum ExploreLoadState { loading, loaded, error }

class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel({required this.repository, required this.locationProvider})
    : _nearbyLookup = NearbyCrossingLookup(repository: repository);

  final MockExploreRepository repository;
  final GeolocatorLocationProvider locationProvider;
  final NearbyCrossingLookup _nearbyLookup;
  ExploreLoadState state = ExploreLoadState.loading;
  String? errorMessage;
  List<Crossing> crossings = [];
  List<Crossing> visibleCrossings = [];
  List<Station> stations = [];
  List<ClosureNotice> notices = [];
  List<Crossing> recent = [];
  bool nearbyUnavailable = false;
  bool noNearbyResults = false;

  Future<void> load() async {
    if (state == ExploreLoadState.loaded) return;
    state = ExploreLoadState.loading;
    notifyListeners();
    try {
      final values = await Future.wait([
        repository.getCrossings(),
        repository.getStations(),
        repository.getNotices(),
        repository.getRecentCrossings(),
      ]);
      crossings = values[0] as List<Crossing>;
      stations = values[1] as List<Station>;
      notices = values[2] as List<ClosureNotice>;
      recent = values[3] as List<Crossing>;
      visibleCrossings = crossings;
      state = ExploreLoadState.loaded;
      errorMessage = null;
    } catch (error) {
      state = ExploreLoadState.error;
      errorMessage = 'Could not load sample crossings: $error';
    }
    notifyListeners();
  }

  Future<void> search(String query) async {
    try {
      visibleCrossings = await repository.searchCrossings(query);
      nearbyUnavailable = false;
      noNearbyResults = false;
      notifyListeners();
    } catch (error) {
      state = ExploreLoadState.error;
      errorMessage = 'Could not search sample crossings: $error';
      notifyListeners();
    }
  }

  Future<void> findNearby() async {
    nearbyUnavailable = false;
    noNearbyResults = false;
    notifyListeners();
    try {
      final result = await locationProvider.getCurrentFix();
      if (result.state != LocationLookupState.available || result.fix == null) {
        nearbyUnavailable = true;
        visibleCrossings = crossings;
        notifyListeners();
        return;
      }
      final fix = result.fix!;
      visibleCrossings = await _nearbyLookup.findNearby(
        fix.point.latitude,
        fix.point.longitude,
      );
      noNearbyResults = visibleCrossings.isEmpty;
      notifyListeners();
    } catch (error) {
      state = ExploreLoadState.error;
      errorMessage = 'Could not find nearby sample crossings: $error';
      notifyListeners();
    }
  }

  Future<void> recordViewed(String crossingId) async {
    repository.recordViewed(crossingId);
    recent = await repository.getRecentCrossings();
    notifyListeners();
  }

  List<String> stationNamesFor(Crossing crossing) {
    return stations
        .where((station) => crossing.stationIds.contains(station.id))
        .map((station) => station.name)
        .toList();
  }
}
