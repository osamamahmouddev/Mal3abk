import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../chat/presentation/screens/team_chat_screen.dart';
import '../../data/models/team_profile_model.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/my_teams_state.dart';

class TeamProfileChatActionWidget extends StatelessWidget {
  const TeamProfileChatActionWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final tooltip = 'matches.challenge.contact_team'.tr(context: context);

    return BlocBuilder<MyTeamsCubit, MyTeamsState>(
      builder: (context, state) => Container(
        width: 42.r,
        height: 42.r,
        decoration: BoxDecoration(
          color: AppColors.white14,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white25),
        ),
        child: IconButton(
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          onPressed: switch (state) {
            MyTeamsSuccess(:final teams) => () async {
              final leadingTeams = teams
                  .where((team) => team.isLeader && team.id != profile.id)
                  .toList(growable: false);

              String? selectedTeamId;
              if (leadingTeams.length == 1) {
                selectedTeamId = leadingTeams.single.id;
              } else if (leadingTeams.length > 1) {
                selectedTeamId = await showModalBottomSheet<String>(
                  context: context,
                  useSafeArea: true,
                  showDragHandle: true,
                  backgroundColor: AppColors.cardBackground,
                  builder: (sheetContext) => ListView(
                    shrinkWrap: true,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20.w,
                      8.h,
                      20.w,
                      24.h,
                    ),
                    children: [
                      Text(
                        'matches.challenge.pick_team'.tr(context: context),
                        style: AppTextStyles.font18Bold,
                      ),
                      SizedBox(height: 12.h),
                      for (final team in leadingTeams)
                        ListTile(
                          title: Text(team.name),
                          trailing: const Icon(AppIcons.chevronLeftRounded),
                          onTap: () => Navigator.pop(sheetContext, team.id),
                        ),
                    ],
                  ),
                );
              } else {
                await showModalBottomSheet<void>(
                  context: context,
                  useSafeArea: true,
                  showDragHandle: true,
                  backgroundColor: AppColors.cardBackground,
                  builder: (sheetContext) => Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      24.w,
                      8.h,
                      24.w,
                      28.h,
                    ),
                    child: Text(
                      'matches.challenge.no_leading_team'.tr(context: context),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.font15Regular,
                    ),
                  ),
                );
              }

              if (!context.mounted || selectedTeamId == null) return;
              Navigator.pushNamed(
                context,
                AppRoutes.teamDirectChat,
                arguments: TeamDirectChatArgs(
                  teamId: selectedTeamId,
                  otherTeamId: profile.id,
                ),
              );
            },
            MyTeamsError() => () => context.read<MyTeamsCubit>().load(),
            _ => null,
          },
          icon: Icon(
            AppIcons.forumOutlined,
            color: AppColors.white,
            size: 21.r,
          ),
        ),
      ),
    );
  }
}
