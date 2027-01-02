import 'package:flutter/material.dart';

import '../widgets/leaderboard_bloc_builder.dart';
import '../widgets/my_team_rank_bar_bloc_builder.dart';

class RankingsScreen extends StatelessWidget {
  const RankingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: const MyTeamRankBarBlocBuilder(),
      body: const LeaderboardBlocBuilder(),
    );
  }
}
