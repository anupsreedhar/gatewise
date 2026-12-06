import 'package:flutter/material.dart';

import '../../../../core/design_system/app_colors.dart';
import '../../domain/models/train_observation.dart';

class TrainObservationTile extends StatelessWidget {
  const TrainObservationTile({
    super.key,
    required this.train,
    required this.now,
  });

  final TrainObservation train;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final stale =
        train.updatedAt == null ||
        now.difference(train.updatedAt!) > const Duration(minutes: 2);
    final identity = [
      if (train.number != null && train.number!.isNotEmpty) train.number,
      if (train.name != null && train.name!.isNotEmpty) train.name,
    ].join(' · ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              identity.isEmpty ? 'Train identity unavailable' : identity,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (train.direction != null) Text('Direction: ${train.direction}'),
            if (stale)
              const Text(
                'Train update is stale; distance and arrival estimates are hidden.',
                style: TextStyle(color: AppColors.criticalText),
              )
            else ...[
              Text(
                train.distanceMeters == null
                    ? 'Distance estimate unavailable'
                    : 'Estimated distance: ${train.distanceMeters!.round()} m',
              ),
              Text(
                train.arrivalInSeconds == null
                    ? 'Arrival estimate unavailable'
                    : 'Estimated arrival: ${_formatDuration(train.arrivalInSeconds!)}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return minutes > 0 ? '$minutes min ${remainder}s' : '$remainder sec';
  }
}
