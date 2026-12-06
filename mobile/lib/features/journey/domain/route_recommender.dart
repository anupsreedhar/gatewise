import 'models/route.dart';

class RouteRecommender {
  const RouteRecommender();

  List<Route> recommend(List<Route> routes) {
    if (routes.length < 2) return routes;
    if (!routes.every(_hasTimeEstimate)) {
      return _withoutRecommendation(routes);
    }

    final minTime = routes.map(_totalSeconds).reduce((a, b) => a < b ? a : b);
    final shortestTimeRoutes = routes
        .where((route) => _totalSeconds(route) == minTime)
        .toList();
    final winner = shortestTimeRoutes.length == 1
        ? shortestTimeRoutes.single
        : _shortestDistance(shortestTimeRoutes);
    if (winner == null) return _withoutRecommendation(routes);

    return routes
        .map(
          (route) => Route(
            id: route.id,
            originLabel: route.originLabel,
            destinationLabel: route.destinationLabel,
            path: route.path,
            distanceMeters: route.distanceMeters,
            estimatedTravelSeconds: route.estimatedTravelSeconds,
            crossingImpacts: route.crossingImpacts,
            isRecommended: route.id == winner.id,
            recommendationReason: route.id != winner.id
                ? null
                : shortestTimeRoutes.length > 1
                ? 'Shortest total-time estimate using the lower end of possible crossing waits; tied routes are ranked by distance.'
                : 'Shortest total-time estimate using the lower end of possible crossing waits.',
          ),
        )
        .toList();
  }

  bool _hasTimeEstimate(Route route) {
    return route.estimatedTravelSeconds != null &&
        route.crossingImpacts.every((impact) => impact.predictedWait != null);
  }

  Route? _shortestDistance(List<Route> routes) {
    if (routes.any((route) => route.distanceMeters == null)) return null;
    final ranked = [...routes]
      ..sort((a, b) {
        final distance = a.distanceMeters!.compareTo(b.distanceMeters!);
        return distance != 0 ? distance : a.id.compareTo(b.id);
      });
    return ranked.first;
  }

  List<Route> _withoutRecommendation(List<Route> routes) => routes
      .map(
        (route) => Route(
          id: route.id,
          originLabel: route.originLabel,
          destinationLabel: route.destinationLabel,
          path: route.path,
          distanceMeters: route.distanceMeters,
          estimatedTravelSeconds: route.estimatedTravelSeconds,
          crossingImpacts: route.crossingImpacts,
          recommendationReason: null,
        ),
      )
      .toList();

  int _totalSeconds(Route route) {
    return route.estimatedTravelSeconds! +
        route.crossingImpacts.fold<int>(
          0,
          (total, impact) => total + impact.predictedWait!.minimumSeconds,
        );
  }
}
