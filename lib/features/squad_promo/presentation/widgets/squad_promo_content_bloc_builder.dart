import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../cubit/squad_promo_cubit.dart';
import '../cubit/squad_promo_state.dart';
import 'squad_promo_invite_card_widget.dart';
import 'squad_promo_progress_card_widget.dart';
import 'squad_promo_team_picker_widget.dart';

class SquadPromoContentBlocBuilder extends StatelessWidget {
  const SquadPromoContentBlocBuilder({required this.shareBaseUrl, super.key});

  final String shareBaseUrl;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SquadPromoCubit, SquadPromoState>(
      builder: (context, state) => switch (state) {
        SquadPromoInitial() ||
        SquadPromoLoading() => const Center(child: CircularProgressIndicator()),
        SquadPromoError(:final message) => Center(
          child: Text(message.tr(context: context)),
        ),
        SquadPromoTeamsLoaded(
          :final teams,
          :final selectedTeamId,
          :final status,
          :final invite,
          :final message,
        ) =>
          teams.isEmpty
              ? CustomCardWidget(
                  child: Text('squad_promo.no_teams'.tr(context: context)),
                )
              : Column(
                  children: [
                    SquadPromoTeamPickerWidget(
                      teams: teams,
                      selectedTeamId: selectedTeamId,
                    ),
                    if (status != null) ...[
                      hSpace(12),
                      SquadPromoProgressCardWidget(status: status),
                      hSpace(12),
                      SquadPromoInviteCardWidget(
                        code: invite?.code,
                        shareBaseUrl: shareBaseUrl,
                        message: message,
                      ),
                    ],
                  ],
                ),
      },
    );
  }
}
