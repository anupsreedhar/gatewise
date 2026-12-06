import 'package:flutter/material.dart';

import '../../domain/models/alternative_route_suggestion.dart';

class AlternativeRouteCard extends StatelessWidget {
  const AlternativeRouteCard({super.key, required this.suggestion});

  final AlternativeRouteSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.alt_route),
        title: const Text('Sample alternative route'),
        subtitle: Text(
          '${suggestion.reason}\n'
          '${suggestion.estimatedTimeSavedSeconds == null ? 'Time saved estimate unavailable' : 'Estimated time saved: ${(suggestion.estimatedTimeSavedSeconds! / 60).ceil()} min'}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
