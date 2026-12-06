import 'package:flutter/material.dart';

import '../../../../core/domain/duration_range.dart';

class WaitEstimatePanel extends StatelessWidget {
  const WaitEstimatePanel({super.key, required this.wait});

  final DurationRange? wait;

  @override
  Widget build(BuildContext context) {
    final text = wait == null
        ? 'Possible wait estimate unavailable'
        : 'Possible wait: ${_minutes(wait!.minimumSeconds)}–${_minutes(wait!.maximumSeconds)} min';
    return Card(
      child: ListTile(
        leading: const Icon(Icons.hourglass_bottom),
        title: const Text('Sample crossing wait'),
        subtitle: Text(text),
      ),
    );
  }

  String _minutes(int seconds) => (seconds / 60).ceil().toString();
}
