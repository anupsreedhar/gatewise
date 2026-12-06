import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models/route.dart';
import '../domain/route_recommender.dart';

class MockJourneyRepository {
  MockJourneyRepository({
    AssetBundle? bundle,
    RouteRecommender recommender = const RouteRecommender(),
  }) : _bundle = bundle ?? rootBundle,
       _recommender = recommender;

  final AssetBundle _bundle;
  final RouteRecommender _recommender;

  Future<List<Route>> findRoutes(String origin, String destination) async {
    if (origin.trim().isEmpty || destination.trim().isEmpty) return const [];
    final decoded =
        jsonDecode(await _bundle.loadString('assets/mock/routes.json'))
            as List<dynamic>;
    final routes = decoded
        .map((item) => Route.fromJson(item as Map<String, dynamic>))
        .where(
          (route) =>
              route.originLabel.toLowerCase().contains(
                origin.trim().toLowerCase(),
              ) &&
              route.destinationLabel.toLowerCase().contains(
                destination.trim().toLowerCase(),
              ),
        )
        .toList();
    return _recommender.recommend(routes);
  }
}
