import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/models/global_challenge_model.dart';
import '../cubit/challenge_teams_cubit.dart';
import '../cubit/challenge_teams_state.dart';
import 'challenge_matchup_header_card_widget.dart';
import 'challenge_team_lineup_card_widget.dart';

class ChallengeMatchupBlocBuilder extends StatelessWidget {
  const ChallengeMatchupBlocBuilder({
    required this.challenge,
    this.scrollController,
    super.key,
  });

  final GlobalChallengeModel challenge;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChallengeTeamsCubit, ChallengeTeamsState>(
      builder: (context, state) => switch (state) {
        ChallengeTeamsSuccess(:final teams) => BallRefreshIndicator(
          onRefresh: () => context.read<ChallengeTeamsCubit>().load(
            challengerTeamId: challenge.challengerTeamId,
            challengedTeamId: challenge.challengedTeamId,
          ),
          child: ListView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
            children: [
              ChallengeMatchupHeaderCardWidget(
                challenge: challenge,
                challenger: teams.challenger,
                challenged: teams.challenged,
              ),
              hSpace(18),
              Text(
                'matches.matchup_lineup_title'.tr(context: context),
                style: AppTextStyles.font18Bold,
              ),
              hSpace(10),
              ChallengeTeamLineupCardWidget(
                profile: teams.challenger,
                opponentName: teams.challenged.name,
                challengeDateUtc: challenge.proposedDateUtc,
              ),
              hSpace(12),
              ChallengeTeamLineupCardWidget(
                profile: teams.challenged,
                opponentName: teams.challenger.name,
                challengeDateUtc: challenge.proposedDateUtc,
              ),
            ],
          ),
        ),
        ChallengeTeamsError(:final message) => ListView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.all(16.w),
          children: [
            SizedBox(
              height: 300.h,
              child: CustomStateWidget(
                title: message.tr(context: context),
                description: '',
                actionText: 'common.retry'.tr(context: context),
                onActionTap: () => context.read<ChallengeTeamsCubit>().load(
                  challengerTeamId: challenge.challengerTeamId,
                  challengedTeamId: challenge.challengedTeamId,
                ),
              ),
            ),
          ],
        ),
        _ => ListView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            SizedBox(
              height: 300.h,
              child: const Center(child: Mal3abakLoadingWidget()),
            ),
          ],
        ),
      },
    );
  }
}
