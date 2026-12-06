import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/core/domain/crossing_status.dart';
import 'package:gatewise/features/crossing_details/domain/crossing_status_resolver.dart';

void main() {
  const resolver = CrossingStatusResolver();

  test('two-minute-old data is current, older data becomes UNKNOWN', () {
    final now = DateTime.utc(2026, 11, 28, 12);
    final current = const CrossingStatusSnapshot(
      status: CrossingStatus.approaching,
      evidence: StatusEvidence.predicted,
      updatedAt: null,
    );
    final atBoundary = CrossingStatusSnapshot(
      status: current.status,
      evidence: current.evidence,
      updatedAt: now.subtract(const Duration(minutes: 2)),
    );
    final stale = CrossingStatusSnapshot(
      status: current.status,
      evidence: current.evidence,
      updatedAt: now.subtract(const Duration(minutes: 2, seconds: 1)),
    );

    expect(
      resolver.resolve(atBoundary, now: now).status,
      CrossingStatus.approaching,
    );
    expect(resolver.resolve(stale, now: now).status, CrossingStatus.unknown);
  });

  test('missing status or timestamp resolves to UNKNOWN', () {
    final resolved = resolver.resolve(
      const CrossingStatusSnapshot(
        status: CrossingStatus.open,
        evidence: StatusEvidence.predicted,
        updatedAt: null,
      ),
      now: DateTime.utc(2026, 11, 28),
    );

    expect(resolved.status, CrossingStatus.unknown);
    expect(
      resolver.resolve(null, now: DateTime.utc(2026, 11, 28)).status,
      CrossingStatus.unknown,
    );
  });

  test('closed status cannot be parsed without telemetry confirmation', () {
    expect(
      () => CrossingStatusSnapshot.fromJson({
        'status': 'CLOSED',
        'evidence': 'PREDICTED',
        'updatedAt': '2026-11-28T12:00:00Z',
      }),
      throwsFormatException,
    );
  });
}
