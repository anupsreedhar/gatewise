import 'package:flutter/material.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../ui/core/widgets/crossing_card.dart';
import '../../../ui/core/widgets/gatewise_app_bar.dart';
import '../../../ui/core/widgets/mock_crossing_map.dart';
import '../../../ui/core/widgets/primary_action_button.dart';
import 'explore_view_model.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.viewModel,
    required this.onCrossingSelected,
    required this.onJourneySelected,
  });

  final ExploreViewModel viewModel;
  final ValueChanged<String> onCrossingSelected;
  final VoidCallback onJourneySelected;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.state == ExploreLoadState.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (model.state == ExploreLoadState.error) {
          return Scaffold(
            appBar: const GateWiseAppBar(title: 'GateWise'),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(model.errorMessage ?? 'Unable to load crossings.'),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: model.load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return Scaffold(
          appBar: const GateWiseAppBar(title: 'GateWise'),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  'Find your crossing',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                const Text('Sample information only · not live railway data'),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: model.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search crossing name',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: model.findNearby,
                  icon: const Icon(Icons.near_me),
                  label: const Text('Find nearby crossings'),
                ),
                if (model.nearbyUnavailable)
                  const _Notice(
                    text:
                        'Location is unavailable or permission was denied. Search and map exploration remain available.',
                  ),
                if (model.noNearbyResults)
                  const _Notice(text: 'No sample crossings were found nearby.'),
                if (model.visibleCrossings.isEmpty && !model.noNearbyResults)
                  const _Notice(
                    text: 'No crossings match that name. Try another search.',
                  ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Crossing map',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text('${model.visibleCrossings.length} results'),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                MockCrossingMap(
                  crossings: model.visibleCrossings,
                  onCrossingSelected: _openCrossing,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionTitle(title: 'Crossings'),
                for (final crossing in model.visibleCrossings)
                  CrossingCard(
                    crossing: crossing,
                    stations: model.stationNamesFor(crossing),
                    onTap: () => _openCrossing(crossing.id),
                  ),
                if (model.recent.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  const _SectionTitle(title: 'Recently viewed'),
                  for (final crossing in model.recent)
                    CrossingCard(
                      crossing: crossing,
                      stations: model.stationNamesFor(crossing),
                      onTap: () => _openCrossing(crossing.id),
                    ),
                ],
                if (model.notices.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  const _SectionTitle(title: 'Predicted closure notices'),
                  for (final notice in model.notices)
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.info_outline,
                          color: Color(0xFF0B5F63),
                        ),
                        title: Text(notice.message),
                        subtitle: const Text('Prediction · sample notice'),
                        onTap: () => _openCrossing(notice.crossingId),
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryActionButton(
                  label: 'Compare a journey',
                  icon: Icons.route,
                  onPressed: widget.onJourneySelected,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCrossing(String id) {
    widget.viewModel.recordViewed(id);
    widget.onCrossingSelected(id);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF0B5F63)),
    ),
  );
}
