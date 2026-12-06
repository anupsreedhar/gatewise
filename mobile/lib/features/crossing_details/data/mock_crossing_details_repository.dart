import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../features/explore/data/mock_explore_repository.dart';
import '../../../features/explore/domain/models/crossing.dart';
import '../../../features/explore/domain/models/station.dart';
import '../domain/models/alternative_route_suggestion.dart';
import '../domain/models/train_observation.dart';

class CrossingDetailsData {
  const CrossingDetailsData({
    required this.crossing,
    required this.stations,
    required this.trains,
    required this.suggestions,
  });

  final Crossing crossing;
  final List<Station> stations;
  final List<TrainObservation> trains;
  final List<AlternativeRouteSuggestion> suggestions;
}

class MockCrossingDetailsRepository {
  MockCrossingDetailsRepository({
    required this.exploreRepository,
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final MockExploreRepository exploreRepository;
  final AssetBundle _bundle;

  Future<CrossingDetailsData?> getDetails(String crossingId) async {
    final crossing = await exploreRepository.getCrossingById(crossingId);
    if (crossing == null) return null;
    final stations = await exploreRepository.getStations();
    final trains = await _readList(
      'assets/mock/trains.json',
      TrainObservation.fromJson,
    );
    final suggestions = await _readList(
      'assets/mock/alternative_route_suggestions.json',
      AlternativeRouteSuggestion.fromJson,
    );
    final stationIds = crossing.stationIds.toSet();
    return CrossingDetailsData(
      crossing: crossing,
      stations: stations
          .where((station) => stationIds.contains(station.id))
          .toList(),
      trains: trains
          .where((train) => train.crossingId == crossingId)
          .map(_refreshCurrentSample)
          .toList(),
      suggestions: suggestions
          .where((suggestion) => suggestion.crossingId == crossingId)
          .toList(),
    );
  }

  Future<List<T>> _readList<T>(
    String path,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final decoded = jsonDecode(await _bundle.loadString(path)) as List<dynamic>;
    return decoded.map((item) => parse(item as Map<String, dynamic>)).toList();
  }

  TrainObservation _refreshCurrentSample(TrainObservation train) {
    if (train.trainId == 'train-stale') return train;
    return TrainObservation(
      trainId: train.trainId,
      crossingId: train.crossingId,
      number: train.number,
      name: train.name,
      direction: train.direction,
      distanceMeters: train.distanceMeters,
      arrivalInSeconds: train.arrivalInSeconds,
      updatedAt: DateTime.now().toUtc().subtract(const Duration(seconds: 45)),
    );
  }
}
