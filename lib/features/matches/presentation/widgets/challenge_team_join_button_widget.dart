import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../teams/presentation/cubit/team_action_cubit.dart';
import '../../../teams/presentation/cubit/team_action_state.dart';

class ChallengeTeamJoinButtonWidget extends StatefulWidget {
  const ChallengeTeamJoinButtonWidget({
    required this.teamId,
    required this.opponentName,
    required this.challengeDateUtc,
    super.key,
  });

  final String teamId;
  final String opponentName;
  final DateTime challengeDateUtc;

  @override
  State<ChallengeTeamJoinButtonWidget> createState() =>
      _ChallengeTeamJoinButtonWidgetState();
}

class _ChallengeTeamJoinButtonWidgetState
    extends State<ChallengeTeamJoinButtonWidget> {
  bool requestSent = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeamActionCubit, TeamActionState>(
      builder: (context, state) {
        final loading = state is TeamActionLoading;
        return CustomButton(
          text: requestSent
              ? 'matches.matchup_request_sent'.tr(context: context)
              : 'matches.matchup_request_join'.tr(context: context),
          icon: Icon(
            requestSent ? Icons.check_circle_outline : Icons.person_add_alt,
            size: 18.r,
            color: requestSent ? AppColors.successText : AppColors.white,
          ),
          type: requestSent
              ? CustomButtonType.outline
              : CustomButtonType.primary,
          isLoading: loading,
          enabled: !requestSent,
          height: 46.h,
          borderRadius: 14,
          textStyle: AppTextStyles.font13Bold.copyWith(
            color: requestSent ? AppColors.successText : AppColors.white,
          ),
          onTap: () async {
            if (requestSent || loading) return;
            final actionCubit = context.read<TeamActionCubit>();
            await actionCubit.requestToJoin(
              widget.teamId,
              message: 'matches.matchup_join_request_message'.tr(
                context: context,
                args: [
                  widget.opponentName,
                  CairoTime.dayAndTime(
                    widget.challengeDateUtc,
                    context.locale.languageCode,
                  ),
                ],
              ),
            );
            if (mounted && actionCubit.state is TeamActionSuccess) {
              setState(() => requestSent = true);
            }
          },
        );
      },
    );
  }
}
