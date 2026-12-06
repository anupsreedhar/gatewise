import 'package:flutter/material.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../features/explore/data/mock_explore_repository.dart';
import '../../../features/explore/domain/models/crossing.dart';
import '../../../ui/core/widgets/gatewise_app_bar.dart';
import 'journey_view_model.dart';
import 'widgets/mock_route_map.dart';
import 'widgets/route_card.dart';

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({
    super.key,
    required this.viewModel,
    required this.exploreRepository,
    required this.onCrossingSelected,
  });

  final JourneyViewModel viewModel;
  final MockExploreRepository exploreRepository;
  final ValueChanged<String> onCrossingSelected;

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  late final TextEditingController _originController;
  late final TextEditingController _destinationController;
  Map<String, Crossing> _crossings = {};

  @override
  void initState() {
    super.initState();
    _originController = TextEditingController(text: 'Central Station');
    _destinationController = TextEditingController(text: 'Riverside Market');
    _loadCrossings();
  }

  Future<void> _loadCrossings() async {
    final crossings = await widget.exploreRepository.getCrossings();
    if (!mounted) return;
    setState(() {
      _crossings = {for (final crossing in crossings) crossing.id: crossing};
    });
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GateWiseAppBar(title: 'Journey comparison'),
      body: AnimatedBuilder(
        animation: widget.viewModel,
        builder: (context, _) {
          final model = widget.viewModel;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const Text('Sample routes only · not live routing'),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _originController,
                decoration: const InputDecoration(
                  labelText: 'From',
                  prefixIcon: Icon(Icons.trip_origin),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'To',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: model.state == JourneyState.loading
                    ? null
                    : _compareRoutes,
                icon: const Icon(Icons.search),
                label: const Text('Compare routes'),
              ),
              if (model.state == JourneyState.loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (model.state == JourneyState.error)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    model.errorMessage ?? 'Unable to compare routes.',
                  ),
                ),
              if (model.state == JourneyState.loaded && model.routes.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'No sample route is available for those locations. Change the source or destination.',
                  ),
                ),
              if (model.routes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                MockRouteMap(routes: model.routes),
                const SizedBox(height: AppSpacing.sm),
                for (final route in model.routes)
                  RouteCard(
                    route: route,
                    crossingNameFor: (id) => _crossings[id]?.name,
                    onCrossingSelected: widget.onCrossingSelected,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _compareRoutes() {
    FocusScope.of(context).unfocus();
    widget.viewModel.search(
      _originController.text,
      _destinationController.text,
    );
  }
}
