import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/media_url.dart';
import '../../data/models/team_followed_model.dart';
import '../../data/models/team_profile_model.dart';
import '../cubit/team_dashboard_cubit.dart';
import '../cubit/team_social_cubit.dart';
import '../cubit/team_social_state.dart';

class TeamFollowCardWidget extends StatelessWidget {
  const TeamFollowCardWidget({required this.profile, super.key});

  final TeamProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeamSocialCubit, TeamSocialState>(
      buildWhen: (previous, current) =>
          previous.busyFollowTargets != current.busyFollowTargets ||
          previous.followedTeams != current.followedTeams ||
          previous.followedTeamsCount != current.followedTeamsCount,
      builder: (context, state) {
        final busy = state.busyFollowTargets.contains(profile.id);
        final followed = profile.isFollowedByCallerTeams;
        final canFollow = !profile.isCallerMember && profile.isPublic;
        final colors = Theme.of(context).colorScheme;
        final lang = context.locale.languageCode;

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _TeamSocialCount(
                        label: 'teams.profile.followers'.tr(context: context),
                        count: profile.followerTeamCount.toLocalizedDigits(
                          lang,
                        ),
                        icon: Icons.groups_outlined,
                        onTap: profile.followerTeamCount == 0
                            ? null
                            : () => _showTeamList(
                                context,
                                title: 'teams.profile.followers'.tr(
                                  context: context,
                                ),
                                emptyMessage: 'teams.profile.followers_empty'
                                    .tr(context: context),
                                load: () => context
                                    .read<TeamSocialCubit>()
                                    .loadTeamFollowers(profile.id),
                              ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 38.h,
                      color: colors.outlineVariant,
                    ),
                    Expanded(
                      child: _TeamSocialCount(
                        label: 'teams.profile.following'.tr(context: context),
                        count: state.followedTeamsCount.toLocalizedDigits(lang),
                        icon: Icons.group_add_outlined,
                        onTap: () => _showFollowing(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (canFollow) ...[
                SizedBox(width: 12.w),
                SizedBox(
                  width: 116.w,
                  child: OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            final cubit = context.read<TeamSocialCubit>();
                            final success = followed
                                ? await cubit.unfollowTeam(profile.id)
                                : await cubit.followTeam(profile.id);
                            if (success && context.mounted) {
                              context.read<TeamDashboardCubit>().load(
                                profile.id,
                              );
                            }
                          },
                    icon: busy
                        ? SizedBox.square(
                            dimension: 14.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            followed ? Icons.check_rounded : Icons.add_rounded,
                            size: 17.r,
                          ),
                    label: Text(
                      (followed
                              ? 'teams.profile.unfollow_team'
                              : 'teams.profile.follow_team')
                          .tr(context: context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: followed
                          ? colors.onSurfaceVariant
                          : colors.primary,
                      visualDensity: VisualDensity.compact,
                      minimumSize: Size(0, 42.h),
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      side: BorderSide(color: colors.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _showFollowing(BuildContext context) async {
    await _showTeamList(
      context,
      title: 'teams.profile.following_list'.tr(context: context),
      emptyMessage: 'teams.profile.following_empty'.tr(context: context),
      load: () => context.read<TeamSocialCubit>().loadFollowedTeams(),
    );
  }

  Future<void> _showTeamList(
    BuildContext context, {
    required String title,
    required String emptyMessage,
    required Future<List<TeamFollowedModel>> Function() load,
  }) async {
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 12.h),
              FutureBuilder<List<TeamFollowedModel>>(
                future: load(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  final teams = snapshot.data ?? const <TeamFollowedModel>[];
                  if (teams.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 22.h),
                      child: Text(
                        emptyMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final team in teams.take(10))
                        _FollowedTeamRow(team: team),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamSocialCount extends StatelessWidget {
  const _TeamSocialCount({
    required this.label,
    required this.count,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String count;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 3.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: colors.primary, size: 17.r),
                SizedBox(width: 5.w),
                Flexible(
                  child: Text(
                    count,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowedTeamRow extends StatelessWidget {
  const _FollowedTeamRow({required this.team});

  final TeamFollowedModel team;

  @override
  Widget build(BuildContext context) {
    final logo = MediaUrl.resolve(team.logoUrl);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21.r,
            backgroundColor: AppColors.brandSurfaceRaised,
            backgroundImage: logo == null
                ? null
                : CachedNetworkImageProvider(logo),
            child: logo == null
                ? Icon(Icons.groups_rounded, color: AppColors.primaryAction)
                : null,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(team.name, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  'teams.profile.matches_against'.tr(
                    context: context,
                    args: [team.matchesAgainst.toString()],
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
