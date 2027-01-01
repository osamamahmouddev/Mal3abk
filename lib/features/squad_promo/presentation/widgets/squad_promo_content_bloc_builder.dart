import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../cubit/squad_promo_cubit.dart';
import '../cubit/squad_promo_state.dart';
import 'squad_promo_action_card_widget.dart';
import 'squad_promo_intro_card_widget.dart';
import 'squad_promo_skeleton_widget.dart';
import 'squad_promo_team_widget.dart';

class SquadPromoContentBlocBuilder extends StatelessWidget {
  const SquadPromoContentBlocBuilder({required this.shareBaseUrl, super.key});

  final String shareBaseUrl;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SquadPromoCubit>();
    return BlocBuilder<SquadPromoCubit, SquadPromoState>(
      builder: (context, state) => switch (state) {
        SquadPromoError(:final message) => CustomStateWidget(
          title: message.tr(context: context),
          description: '',
          actionText: 'common.retry'.tr(context: context),
          onActionTap: cubit.load,
        ),
        _ => BallRefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            children: [
              const SquadPromoIntroCardWidget(),
              hSpace(12),
              switch (state) {
                SquadPromoTeamsLoaded(:final teams) when teams.isEmpty =>
                  SquadPromoActionCardWidget(
                    messageKey: 'squad_promo.no_teams',
                    actionKey: 'squad_promo.open_teams',
                    onAction: () async {
                      await Navigator.of(context).pushNamed(AppRoutes.myTeams);
                      await cubit.refresh();
                    },
                  ),
                final SquadPromoTeamsLoaded loaded => SquadPromoTeamWidget(
                  state: loaded,
                  shareBaseUrl: shareBaseUrl,
                  onRetry: cubit.refresh,
                ),
                _ => const SquadPromoSkeletonWidget(),
              },
            ],
          ),
        ),
      },
    );
  }
}
