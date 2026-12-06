import 'package:flutter/material.dart';

import '../../../features/explore/domain/models/crossing.dart';

class CrossingCard extends StatelessWidget {
  const CrossingCard({
    super.key,
    required this.crossing,
    required this.stations,
    required this.onTap,
  });

  final Crossing crossing;
  final List<String> stations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final location = crossing.location;
    final description = [
      if (stations.isNotEmpty) stations.join(', '),
      if (location != null)
        '${location.latitude.toStringAsFixed(3)}, ${location.longitude.toStringAsFixed(3)}',
    ].join(' · ');
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE2F1F1),
          child: Icon(Icons.train, color: Color(0xFF0B5F63)),
        ),
        title: Text(crossing.name),
        subtitle: Text(
          description.isEmpty ? 'Location details unavailable' : description,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
