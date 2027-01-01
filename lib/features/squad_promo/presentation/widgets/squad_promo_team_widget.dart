import 'package:flutter/material.dart';

import '../../../../core/app/app_spaces.dart';
import '../cubit/squad_promo_state.dart';
import 'squad_promo_action_card_widget.dart';
import 'squad_promo_invite_card_widget.dart';
import 'squad_promo_progress_card_widget.dart';
import 'squad_promo_skeleton_widget.dart';
import 'squad_promo_team_picker_widget.dart';

/// The chosen team, how far its squad got, and the link that completes it.
class SquadPromoTeamWidget extends StatelessWidget {
  const SquadPromoTeamWidget({
    required this.state,
    required this.shareBaseUrl,
    required this.onRetry,
    super.key,
  });

  final SquadPromoTeamsLoaded state;
  final String shareBaseUrl;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final status = state.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SquadPromoTeamPickerWidget(
          teams: state.teams,
          selectedTeamId: state.selectedTeamId,
        ),
        hSpace(12),
        if (status != null) ...[
          SquadPromoProgressCardWidget(status: status),
          if (status.canInvite) ...[
            hSpace(12),
            SquadPromoInviteCardWidget(
              code: state.invite?.code,
              shareBaseUrl: shareBaseUrl,
              isCreating: state.isCreatingInvite,
              message: state.message,
            ),
          ],
        ] else if (state.message case final message?)
          SquadPromoActionCardWidget(
            messageKey: message,
            actionKey: 'common.retry',
            onAction: onRetry,
          )
        else
          const SquadPromoSkeletonWidget(),
      ],
    );
  }
}
