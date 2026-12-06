import 'crossing.dart';

class Station {
  const Station({required this.id, required this.name, this.location});

  final String id;
  final String name;
  final GeoPoint? location;

  factory Station.fromJson(Map<String, dynamic> json) => Station(
    id: json['id'] as String,
    name: json['name'] as String,
    location: json['location'] == null
        ? null
        : GeoPoint.fromJson(json['location'] as Map<String, dynamic>),
  );
}
