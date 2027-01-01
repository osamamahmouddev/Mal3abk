import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/team_discovery_model.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/my_teams_state.dart';
import '../cubit/team_social_cubit.dart';
import '../cubit/team_social_state.dart';
import 'discover_team_card_widget.dart';

class DiscoverTeamCardMembershipBlocBuilder extends StatelessWidget {
  const DiscoverTeamCardMembershipBlocBuilder({required this.team, super.key});

  final TeamDiscoveryModel team;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyTeamsCubit, MyTeamsState>(
      builder: (context, state) {
        final isMyTeam = switch (state) {
          MyTeamsSuccess(:final teams) => teams.any(
            (myTeam) => myTeam.id == team.id,
          ),
          _ => false,
        };
        return BlocBuilder<TeamSocialCubit, TeamSocialState>(
          buildWhen: (previous, current) => previous.stories != current.stories,
          builder: (context, socialState) {
            final teamStories = socialState.stories
                .where((story) => story.teamId == team.id)
                .toList(growable: false);
            return DiscoverTeamCardWidget(
              team: team,
              isMyTeam: isMyTeam,
              hasActiveStory: teamStories.isNotEmpty,
              storyPreviewUrl: teamStories.isEmpty
                  ? null
                  : teamStories.first.mediaUrl,
            );
          },
        );
      },
    );
  }
}
