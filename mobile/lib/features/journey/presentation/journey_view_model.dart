import 'package:flutter/foundation.dart';

import '../data/mock_journey_repository.dart';
import '../domain/models/route.dart';

enum JourneyState { idle, loading, loaded, error }

class JourneyViewModel extends ChangeNotifier {
  JourneyViewModel({required this.repository});

  final MockJourneyRepository repository;
  JourneyState state = JourneyState.idle;
  List<Route> routes = [];
  String? errorMessage;

  Future<void> search(String origin, String destination) async {
    if (origin.trim().isEmpty || destination.trim().isEmpty) {
      state = JourneyState.error;
      errorMessage = 'Enter both a source and destination.';
      notifyListeners();
      return;
    }
    state = JourneyState.loading;
    errorMessage = null;
    notifyListeners();
    try {
      routes = await repository.findRoutes(origin, destination);
      state = JourneyState.loaded;
    } catch (error) {
      state = JourneyState.error;
      errorMessage = 'Could not load sample routes: $error';
    }
    notifyListeners();
  }
}
