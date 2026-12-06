import 'package:flutter/foundation.dart';

import '../data/mock_crossing_details_repository.dart';
import '../domain/models/mock_subscription.dart';

enum CrossingDetailsState { loading, loaded, missing, error }

class CrossingDetailsViewModel extends ChangeNotifier {
  CrossingDetailsViewModel({
    required this.crossingId,
    required this.repository,
  });

  final String crossingId;
  final MockCrossingDetailsRepository repository;
  CrossingDetailsState state = CrossingDetailsState.loading;
  CrossingDetailsData? data;
  String? errorMessage;
  bool subscribed = false;

  Future<void> load() async {
    state = CrossingDetailsState.loading;
    notifyListeners();
    try {
      data = await repository.getDetails(crossingId);
      state = data == null
          ? CrossingDetailsState.missing
          : CrossingDetailsState.loaded;
      errorMessage = null;
    } catch (error) {
      state = CrossingDetailsState.error;
      errorMessage = 'Could not load crossing details: $error';
    }
    notifyListeners();
  }

  void toggleSubscription() {
    subscribed = !subscribed;
    final MockSubscription subscription = MockSubscription(
      crossingId: crossingId,
      isSubscribed: subscribed,
    );
    subscribed = subscription.isSubscribed;
    notifyListeners();
  }
}
