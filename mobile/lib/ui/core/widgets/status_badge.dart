import 'package:flutter/material.dart';

import '../../../core/design_system/app_colors.dart';
import '../../../core/domain/crossing_status.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.snapshot});

  final CrossingStatusSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final color = switch (snapshot.status) {
      CrossingStatus.open => AppColors.open,
      CrossingStatus.approaching ||
      CrossingStatus.closing => AppColors.darkTeal,
      CrossingStatus.closed => AppColors.criticalText,
      CrossingStatus.unknown => AppColors.secondary,
    };
    final status = statusLabel(snapshot.status);
    final evidence = evidenceLabel(snapshot.evidence);
    return Semantics(
      label: '$status. $evidence.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 9, color: color),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                '$status · $evidence',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
