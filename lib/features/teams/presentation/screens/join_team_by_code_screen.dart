import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/squad_promo_deep_link.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/plain_note_box_widget.dart';
import '../../../squad_promo/presentation/widgets/squad_promo_join_intro_widget.dart';
import '../cubit/team_invite_preview_cubit.dart';
import '../widgets/join_team_bloc_listener.dart';
import '../widgets/join_team_code_field_widget.dart';
import '../widgets/join_team_submit_bloc_builder.dart';
import '../widgets/team_invite_preview_bloc_builder.dart';

class JoinTeamByCodeScreen extends HookWidget {
  const JoinTeamByCodeScreen({this.initialCode, super.key});

  final String? initialCode;

  @override
  Widget build(BuildContext context) {
    final codeController = useTextEditingController(text: initialCode);
    // A campaign code is long and never typed: it only comes from its link.
    final fromSquadLink = SquadPromoDeepLink.normalize(initialCode) != null;
    // Shows the team as soon as the code is complete, from a link or typed.
    useEffect(() {
      final preview = context.read<TeamInvitePreviewCubit>();
      void onChanged() => preview.codeChanged(codeController.text);
      onChanged();
      codeController.addListener(onChanged);
      return () => codeController.removeListener(onChanged);
    }, [codeController]);

    return JoinTeamBlocListener(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBarWidget(
          title: 'teams.join.title'.tr(context: context),
        ),
        bottomNavigationBar: BottomActionBarWidget(
          child: JoinTeamSubmitBlocBuilder(controller: codeController),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
          children: [
            if (fromSquadLink)
              const SquadPromoJoinIntroWidget()
            else
              JoinTeamCodeFieldWidget(
                controller: codeController,
                autofocus: initialCode == null,
              ),
            const TeamInvitePreviewBlocBuilder(),
            hSpace(24),
            PlainNoteBoxWidget(
              text: 'teams.join.privacy_note'.tr(context: context),
            ),
          ],
        ),
      ),
    );
  }
}
