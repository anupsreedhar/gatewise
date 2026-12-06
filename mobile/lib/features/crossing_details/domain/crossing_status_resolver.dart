import '../../../core/domain/crossing_status.dart';

class CrossingStatusResolver {
  const CrossingStatusResolver({this.staleAfter = const Duration(minutes: 2)});

  final Duration staleAfter;

  CrossingStatusSnapshot resolve(
    CrossingStatusSnapshot? snapshot, {
    required DateTime now,
  }) {
    if (snapshot == null || snapshot.updatedAt == null) {
      return const CrossingStatusSnapshot(
        status: CrossingStatus.unknown,
        evidence: StatusEvidence.predicted,
        updatedAt: null,
        explanation: 'Current crossing information is unavailable.',
      );
    }
    if (now.difference(snapshot.updatedAt!) > staleAfter) {
      return CrossingStatusSnapshot(
        status: CrossingStatus.unknown,
        evidence: snapshot.evidence,
        updatedAt: snapshot.updatedAt,
        explanation: 'Information is stale; current status is unknown.',
      );
    }
    return snapshot;
  }
}
