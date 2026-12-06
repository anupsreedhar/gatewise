import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:gatewise/app/gatewise_app.dart';
import 'package:flutter/material.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('crossing, journey, and route links preserve crossing identity', (
    tester,
  ) async {
    await tester.pumpWidget(const GateWiseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open Riverside Level Crossing'));
    await tester.pumpAndSettle();
    expect(find.text('Riverside Level Crossing'), findsOneWidget);
    expect(find.text('SAMPLE DATA · NOT LIVE'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare a journey'));
    await tester.pumpAndSettle();
    expect(find.text('Journey comparison'), findsOneWidget);
    await tester.tap(find.text('Compare routes'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Riverside Level Crossing'));
    await tester.pumpAndSettle();
    expect(find.text('Riverside Level Crossing'), findsOneWidget);
    expect(find.text('SAMPLE DATA · NOT LIVE'), findsOneWidget);
  });
}
