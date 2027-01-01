import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/global_challenge_model.dart';
import '../cubit/challenge_teams_cubit.dart';
import '../widgets/challenge_matchup_bloc_builder.dart';
import '../widgets/challenge_matchup_join_bloc_listener_widget.dart';
import '../../../teams/presentation/cubit/team_action_cubit.dart';

class ChallengeMatchupBottomSheetWidget extends StatelessWidget {
  const ChallengeMatchupBottomSheetWidget({required this.challenge, super.key});

  final GlobalChallengeModel challenge;

  static Future<void> show(
    BuildContext context, {
    required GlobalChallengeModel challenge,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.brandSurface.withValues(alpha: 0.42),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<ChallengeTeamsCubit>(
          create: (_) => sl<ChallengeTeamsCubit>()
            ..load(
              challengerTeamId: challenge.challengerTeamId,
              challengedTeamId: challenge.challengedTeamId,
            ),
        ),
        BlocProvider<TeamActionCubit>(create: (_) => sl<TeamActionCubit>()),
      ],
      child: ChallengeMatchupBottomSheetWidget(challenge: challenge),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ChallengeMatchupJoinBlocListenerWidget(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.52,
        maxChildSize: 1,
        snap: true,
        snapSizes: const [0.68, 1],
        builder: (context, scrollController) => Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              Container(
                width: 42.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.borderInput,
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(18.w, 9.h, 12.w, 3.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'matches.matchup_title'.tr(context: context),
                        style: AppTextStyles.font18Bold.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'common.cancel'.tr(context: context),
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ChallengeMatchupBlocBuilder(
                  challenge: challenge,
                  scrollController: scrollController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
