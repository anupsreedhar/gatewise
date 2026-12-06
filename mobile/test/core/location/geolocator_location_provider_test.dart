import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gatewise/core/location/geolocator_location_provider.dart';
import 'package:gatewise/features/explore/domain/models/location_fix.dart';

void main() {
  group('GeolocatorLocationProvider', () {
    test(
      'requests permission only after a denied check and returns a fix',
      () async {
        final platform = FakeGeolocatorPlatform(
          permission: LocationPermission.denied,
          requestedPermission: LocationPermission.whileInUse,
        );

        final result = await GeolocatorLocationProvider(
          platform: platform,
        ).getCurrentFix();

        expect(platform.requestCount, 1);
        expect(result.state, LocationLookupState.available);
        expect(result.fix?.point.latitude, 12.97);
      },
    );

    test(
      'does not request permission when access is permanently denied',
      () async {
        final platform = FakeGeolocatorPlatform(
          permission: LocationPermission.deniedForever,
        );

        final result = await GeolocatorLocationProvider(
          platform: platform,
        ).getCurrentFix();

        expect(platform.requestCount, 0);
        expect(result.state, LocationLookupState.denied);
      },
    );

    test('reports disabled services explicitly', () async {
      final platform = FakeGeolocatorPlatform(serviceEnabled: false);

      final result = await GeolocatorLocationProvider(
        platform: platform,
      ).getCurrentFix();

      expect(result.state, LocationLookupState.serviceUnavailable);
    });

    test('reports a timed-out current location as unavailable', () async {
      final platform = FakeGeolocatorPlatform()
        ..positionError = TimeoutException('No fix received.');

      final result = await GeolocatorLocationProvider(
        platform: platform,
      ).getCurrentFix();

      expect(result.state, LocationLookupState.unavailable);
    });
  });
}

class FakeGeolocatorPlatform extends GeolocatorPlatform {
  FakeGeolocatorPlatform({
    this.permission = LocationPermission.whileInUse,
    this.requestedPermission = LocationPermission.whileInUse,
    this.serviceEnabled = true,
  });

  LocationPermission permission;
  final LocationPermission requestedPermission;
  final bool serviceEnabled;
  int requestCount = 0;
  Object? positionError;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requestCount++;
    permission = requestedPermission;
    return permission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (positionError != null) throw positionError!;
    return Position(
      longitude: 77.59,
      latitude: 12.97,
      timestamp: DateTime.utc(2026, 11, 28),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}
