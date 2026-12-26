import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../teams/presentation/cubit/team_action_cubit.dart';
import '../../../teams/presentation/cubit/team_action_state.dart';
import '../../../teams/presentation/cubit/team_action_type.dart';

class ChallengeMatchupJoinBlocListenerWidget extends StatelessWidget {
  const ChallengeMatchupJoinBlocListenerWidget({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeamActionCubit, TeamActionState>(
      listener: (context, state) {
        switch (state) {
          case TeamActionSuccess(action: TeamActionType.requestToJoin):
            AppTopSnackBar.showSuccess(
              context,
              'matches.matchup_request_sent'.tr(context: context),
            );
          case TeamActionError(:final message):
            AppTopSnackBar.showError(context, message.tr(context: context));
          default:
            break;
        }
      },
      child: child,
    );
  }
}
