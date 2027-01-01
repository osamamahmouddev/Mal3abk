import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/discover_teams_cubit.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/my_teams_state.dart';

class DiscoverTeamsDefaultLocationBlocListener extends StatefulWidget {
  const DiscoverTeamsDefaultLocationBlocListener({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<DiscoverTeamsDefaultLocationBlocListener> createState() =>
      _DiscoverTeamsDefaultLocationBlocListenerState();
}

class _DiscoverTeamsDefaultLocationBlocListenerState
    extends State<DiscoverTeamsDefaultLocationBlocListener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) handleMyTeamsState(context.read<MyTeamsCubit>().state);
    });
  }

  void handleMyTeamsState(MyTeamsState state) {
    final discoverCubit = context.read<DiscoverTeamsCubit>();
    switch (state) {
      case MyTeamsSuccess(:final teams) when teams.isNotEmpty:
        final team = teams.first;
        discoverCubit.loadForDefaultTeamLocation(
          city: team.city,
          governorate: team.governorate,
          district: team.district,
        );
      case MyTeamsSuccess():
        discoverCubit.loadWithoutTeamLocation();
      case MyTeamsError():
        discoverCubit.load(query: discoverCubit.search);
      default:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MyTeamsCubit, MyTeamsState>(
      listenWhen: (previous, current) =>
          current is MyTeamsSuccess || current is MyTeamsError,
      listener: (context, state) => handleMyTeamsState(state),
      child: widget.child,
    );
  }
}
