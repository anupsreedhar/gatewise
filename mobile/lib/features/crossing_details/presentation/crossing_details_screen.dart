import 'package:flutter/material.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/crossing_status.dart';
import '../../../ui/core/widgets/gatewise_app_bar.dart';
import '../../../ui/core/widgets/status_badge.dart';
import '../domain/crossing_status_resolver.dart';
import 'crossing_details_view_model.dart';
import 'widgets/alternative_route_card.dart';
import 'widgets/train_observation_tile.dart';
import 'widgets/wait_estimate_panel.dart';

class CrossingDetailsScreen extends StatefulWidget {
  const CrossingDetailsScreen({
    super.key,
    required this.viewModel,
    required this.onJourneySelected,
  });

  final CrossingDetailsViewModel viewModel;
  final VoidCallback onJourneySelected;

  @override
  State<CrossingDetailsScreen> createState() => _CrossingDetailsScreenState();
}

class _CrossingDetailsScreenState extends State<CrossingDetailsScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.state == CrossingDetailsState.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (model.state == CrossingDetailsState.error ||
            model.state == CrossingDetailsState.missing) {
          return Scaffold(
            appBar: const GateWiseAppBar(title: 'Crossing details'),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    model.errorMessage ??
                        'This crossing is not available in the sample data.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: model.state == CrossingDetailsState.error
                        ? model.load
                        : () => Navigator.of(context).maybePop(),
                    child: Text(
                      model.state == CrossingDetailsState.error
                          ? 'Retry'
                          : 'Go back',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final data = model.data!;
        final now = DateTime.now().toUtc();
        final hasStaleTrain =
            data.trains.isEmpty ||
            data.trains.any(
              (train) =>
                  train.updatedAt == null ||
                  now.difference(train.updatedAt!) > const Duration(minutes: 2),
            );
        var snapshot = const CrossingStatusResolver().resolve(
          data.crossing.statusSnapshot,
          now: now,
        );
        if (hasStaleTrain) {
          snapshot = CrossingStatusSnapshot(
            status: CrossingStatus.unknown,
            evidence: snapshot.evidence,
            updatedAt: snapshot.updatedAt,
            explanation:
                'Train information is stale; current status is unknown.',
          );
        }
        final location = data.crossing.location;
        return Scaffold(
          appBar: const GateWiseAppBar(title: 'Crossing details'),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              const Text('SAMPLE DATA · NOT LIVE'),
              const SizedBox(height: 4),
              Text(
                data.crossing.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                location == null
                    ? 'Location unavailable'
                    : 'Location: ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
              ),
              const SizedBox(height: 8),
              Text(
                data.stations.isEmpty
                    ? 'Nearby stations unavailable'
                    : 'Nearby stations: ${data.stations.map((station) => station.name).join(', ')}',
              ),
              const SizedBox(height: AppSpacing.md),
              StatusBadge(snapshot: snapshot),
              const SizedBox(height: 8),
              Text(
                snapshot.explanation ??
                    'Status is based on sample predictions.',
              ),
              Text(
                snapshot.updatedAt == null
                    ? 'Last updated time unavailable'
                    : 'Last sample update: ${snapshot.updatedAt!.toLocal()}',
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Approaching trains',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (data.trains.isEmpty)
                const Text('Current train information is unavailable.')
              else
                for (final train in data.trains)
                  TrainObservationTile(train: train, now: now),
              const SizedBox(height: AppSpacing.sm),
              WaitEstimatePanel(
                wait: snapshot.status == CrossingStatus.unknown
                    ? null
                    : data.crossing.predictedWait,
              ),
              for (final suggestion in data.suggestions)
                AlternativeRouteCard(suggestion: suggestion),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: model.toggleSubscription,
                icon: Icon(
                  model.subscribed
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                ),
                label: Text(
                  model.subscribed
                      ? 'Sample subscription on'
                      : 'Notify me (sample toggle)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: widget.onJourneySelected,
                icon: const Icon(Icons.route),
                label: const Text('Compare journeys'),
              ),
            ],
          ),
        );
      },
    );
  }
}
