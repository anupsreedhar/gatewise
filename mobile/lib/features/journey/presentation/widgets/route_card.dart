import 'package:flutter/material.dart';

import '../../../../core/design_system/app_colors.dart';
import '../../domain/models/route.dart' as journey;

class RouteCard extends StatelessWidget {
  const RouteCard({
    super.key,
    required this.route,
    required this.crossingNameFor,
    required this.onCrossingSelected,
  });

  final journey.Route route;
  final String? Function(String id) crossingNameFor;
  final ValueChanged<String> onCrossingSelected;

  @override
  Widget build(BuildContext context) {
    final impacts = [...route.crossingImpacts]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${route.originLabel} → ${route.destinationLabel}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (route.isRecommended)
                  const Chip(
                    avatar: Icon(Icons.star, size: 18),
                    label: Text('Recommended'),
                  ),
              ],
            ),
            Text(
              route.estimatedTravelSeconds == null
                  ? 'Travel-time estimate unavailable'
                  : 'Estimated travel: ${_duration(route.estimatedTravelSeconds!)}',
            ),
            Text(
              route.distanceMeters == null
                  ? 'Distance estimate unavailable'
                  : 'Approx. ${(route.distanceMeters! / 1000).toStringAsFixed(1)} km',
            ),
            if (route.recommendationReason != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  route.recommendationReason!,
                  style: const TextStyle(color: AppColors.darkTeal),
                ),
              ),
            const Divider(height: 24),
            Text('Crossings (${impacts.length})'),
            if (impacts.isEmpty)
              const Text('No crossings listed for this sample route.'),
            for (final impact in impacts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  crossingNameFor(impact.crossingId) ??
                      'Crossing details unavailable',
                ),
                subtitle: Text(
                  impact.predictedWait == null
                      ? 'Possible wait estimate unavailable'
                      : 'Possible wait: ${_duration(impact.predictedWait!.minimumSeconds)}–${_duration(impact.predictedWait!.maximumSeconds)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: crossingNameFor(impact.crossingId) == null
                    ? null
                    : () => onCrossingSelected(impact.crossingId),
              ),
          ],
        ),
      ),
    );
  }

  String _duration(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return minutes > 0 ? '$minutes min ${rest}s' : '$rest sec';
  }
}
