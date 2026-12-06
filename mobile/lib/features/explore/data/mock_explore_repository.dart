import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/domain/crossing_status.dart';
import '../domain/models/closure_notice.dart';
import '../domain/models/crossing.dart';
import '../domain/models/recent_crossing.dart';
import '../domain/models/station.dart';

class MockExploreRepository {
  MockExploreRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final List<RecentCrossing> _recent = [];

  Future<List<Crossing>> getCrossings() async {
    final decoded =
        jsonDecode(await _bundle.loadString('assets/mock/crossings.json'))
            as List<dynamic>;
    final now = DateTime.now().toUtc();
    return decoded.map((item) {
      final crossing = Crossing.fromJson(item as Map<String, dynamic>);
      if (crossing.id == 'crossing-hillview') return crossing;
      final snapshot = crossing.statusSnapshot;
      return Crossing(
        id: crossing.id,
        name: crossing.name,
        location: crossing.location,
        stationIds: crossing.stationIds,
        statusSnapshot: snapshot == null
            ? null
            : CrossingStatusSnapshot(
                status: snapshot.status,
                evidence: snapshot.evidence,
                updatedAt: now.subtract(const Duration(seconds: 45)),
                explanation: snapshot.explanation,
              ),
        trainObservationIds: crossing.trainObservationIds,
        predictedWait: crossing.predictedWait,
        updatedAt: now.subtract(const Duration(seconds: 45)),
      );
    }).toList();
  }

  Future<List<Station>> getStations() async {
    final decoded =
        jsonDecode(await _bundle.loadString('assets/mock/stations.json'))
            as List<dynamic>;
    return decoded
        .map((item) => Station.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ClosureNotice>> getNotices() async {
    final decoded =
        jsonDecode(await _bundle.loadString('assets/mock/notices.json'))
            as List<dynamic>;
    return decoded
        .map((item) => ClosureNotice.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Crossing>> searchCrossings(String query) async {
    final normalized = query.trim().toLowerCase();
    final crossings = await getCrossings();
    if (normalized.isEmpty) return crossings;
    return crossings
        .where((crossing) => crossing.name.toLowerCase().contains(normalized))
        .toList();
  }

  Future<Crossing?> getCrossingById(String id) async {
    for (final crossing in await getCrossings()) {
      if (crossing.id == id) return crossing;
    }
    return null;
  }

  Future<List<Crossing>> getRecentCrossings() async {
    final crossings = await getCrossings();
    final byId = {for (final crossing in crossings) crossing.id: crossing};
    return _recent
        .map((recent) => byId[recent.crossingId])
        .whereType<Crossing>()
        .toList();
  }

  void recordViewed(String crossingId, {DateTime? viewedAt}) {
    _recent.removeWhere((recent) => recent.crossingId == crossingId);
    _recent.insert(
      0,
      RecentCrossing(
        crossingId: crossingId,
        viewedAt: viewedAt ?? DateTime.now(),
      ),
    );
    if (_recent.length > 5) _recent.removeRange(5, _recent.length);
  }
}
