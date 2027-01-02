import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../data/models/global_challenge_model.dart';
import '../widgets/challenge_matchup_bloc_builder.dart';
import '../widgets/challenge_matchup_join_bloc_listener_widget.dart';

class ChallengeMatchupScreen extends StatelessWidget {
  const ChallengeMatchupScreen({required this.challenge, super.key});

  final GlobalChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    return ChallengeMatchupJoinBlocListenerWidget(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBarWidget(
          title: 'matches.matchup_title'.tr(context: context),
        ),
        body: SafeArea(
          child: ChallengeMatchupBlocBuilder(challenge: challenge),
        ),
      ),
    );
  }
}
