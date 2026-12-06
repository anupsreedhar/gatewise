import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/app/gatewise_app.dart';

void main() {
  testWidgets('Explore loads local crossing discovery UI', (tester) async {
    await tester.pumpWidget(const GateWiseApp());
    await tester.pumpAndSettle();

    expect(find.text('Find your crossing'), findsOneWidget);
    expect(find.text('Riverside Level Crossing'), findsOneWidget);
    expect(
      find.text('Sample information only · not live railway data'),
      findsOneWidget,
    );
  });
}
