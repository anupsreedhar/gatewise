import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../features/explore/domain/models/crossing.dart';
import '../../features/explore/domain/models/location_fix.dart';

class GeolocatorLocationProvider {
  GeolocatorLocationProvider({GeolocatorPlatform? platform})
    : _platform = platform ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _platform;

  Future<LocationLookupResult> getCurrentFix() async {
    if (!await _platform.isLocationServiceEnabled()) {
      return const LocationLookupResult.serviceUnavailable();
    }

    var permission = await _platform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _platform.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever ||
        permission == LocationPermission.unableToDetermine) {
      return const LocationLookupResult.denied();
    }

    try {
      final position = await _platform.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationLookupResult.available(
        LocationFix(
          point: GeoPoint(
            latitude: position.latitude,
            longitude: position.longitude,
          ),
          accuracyMeters: position.accuracy,
          capturedAt: position.timestamp,
        ),
      );
    } on LocationServiceDisabledException {
      return const LocationLookupResult.serviceUnavailable();
    } on PermissionDeniedException {
      return const LocationLookupResult.denied();
    } on TimeoutException {
      return const LocationLookupResult.unavailable();
    }
  }
}
