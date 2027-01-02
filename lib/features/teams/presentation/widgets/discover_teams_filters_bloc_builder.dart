import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/team_discovery_filters.dart';
import '../cubit/discover_teams_cubit.dart';
import '../cubit/discover_teams_state.dart';
import 'discover_teams_filters_widget.dart';

class DiscoverTeamsFiltersBlocBuilder extends StatelessWidget {
  const DiscoverTeamsFiltersBlocBuilder({required this.onApply, super.key});

  final ValueChanged<TeamDiscoveryFilters> onApply;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverTeamsCubit, DiscoverTeamsState>(
      builder: (context, state) => DiscoverTeamsFiltersWidget(
        filters: context.read<DiscoverTeamsCubit>().filters,
        onApply: onApply,
      ),
    );
  }
}
