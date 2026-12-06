import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/core/domain/crossing_status.dart';
import 'package:gatewise/ui/core/widgets/status_badge.dart';

void main() {
  for (final status in CrossingStatus.values) {
    testWidgets('renders ${statusLabel(status)} as readable status text', (
      tester,
    ) async {
      final snapshot = CrossingStatusSnapshot(
        status: status,
        evidence: StatusEvidence.predicted,
        updatedAt: null,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: StatusBadge(snapshot: snapshot)),
        ),
      );

      expect(find.textContaining(statusLabel(status)), findsOneWidget);
    });
  }

  testWidgets('labels status and evidence in visible and semantic text', (
    tester,
  ) async {
    const snapshot = CrossingStatusSnapshot(
      status: CrossingStatus.approaching,
      evidence: StatusEvidence.predicted,
      updatedAt: null,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusBadge(snapshot: snapshot)),
      ),
    );

    expect(find.text('APPROACHING · Predicted'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(StatusBadge)),
      matchesSemantics(label: 'APPROACHING. Predicted.'),
    );
  });

  testWidgets('clearly distinguishes telemetry-confirmed closure', (
    tester,
  ) async {
    const snapshot = CrossingStatusSnapshot(
      status: CrossingStatus.closed,
      evidence: StatusEvidence.telemetryConfirmed,
      updatedAt: null,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusBadge(snapshot: snapshot)),
      ),
    );

    expect(find.text('CLOSED · Telemetry-confirmed'), findsOneWidget);
  });
}
