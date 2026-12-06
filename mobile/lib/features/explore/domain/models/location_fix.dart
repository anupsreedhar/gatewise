import 'crossing.dart';

class LocationFix {
  const LocationFix({
    required this.point,
    required this.capturedAt,
    this.accuracyMeters,
  }) : assert(accuracyMeters == null || accuracyMeters >= 0);

  final GeoPoint point;
  final double? accuracyMeters;
  final DateTime capturedAt;
}

enum LocationLookupState { available, denied, serviceUnavailable, unavailable }

class LocationLookupResult {
  const LocationLookupResult._(this.state, this.fix);

  const LocationLookupResult.available(LocationFix fix)
    : this._(LocationLookupState.available, fix);
  const LocationLookupResult.denied()
    : this._(LocationLookupState.denied, null);
  const LocationLookupResult.serviceUnavailable()
    : this._(LocationLookupState.serviceUnavailable, null);
  const LocationLookupResult.unavailable()
    : this._(LocationLookupState.unavailable, null);

  final LocationLookupState state;
  final LocationFix? fix;
}
