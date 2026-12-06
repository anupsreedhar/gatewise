import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gatewise/features/explore/domain/models/crossing.dart';
import 'package:gatewise/ui/core/widgets/crossing_card.dart';

void main() {
  testWidgets('disambiguates similar crossings with station and location', (
    tester,
  ) async {
    const crossing = Crossing(
      id: 'crossing-1',
      name: 'Riverside Crossing',
      location: GeoPoint(latitude: 12.97, longitude: 77.59),
      stationIds: ['station-1'],
      trainObservationIds: [],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CrossingCard(
            crossing: crossing,
            stations: ['Central Station'],
            onTap: _noop,
          ),
        ),
      ),
    );

    expect(find.text('Central Station · 12.970, 77.590'), findsOneWidget);
  });
}

void _noop() {}
