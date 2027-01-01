import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../data/models/team_story_model.dart';
import '../../data/models/team_summary_model.dart';
import '../cubit/my_teams_state.dart';
import '../cubit/my_teams_cubit.dart';
import '../cubit/team_social_cubit.dart';
import '../cubit/team_social_state.dart';
import '../models/team_stories_route_args.dart';

class TeamStoriesFeedWidget extends StatelessWidget {
  const TeamStoriesFeedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyTeamsCubit, MyTeamsState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      builder: (context, myTeamsState) {
        final List<TeamSummaryModel> teams = switch (myTeamsState) {
          MyTeamsSuccess(:final teams) => teams,
          _ => const [],
        };
        final publishableTeams = teams
            .where((team) => team.isLeader && team.isPublic)
            .toList(growable: false);

        return BlocBuilder<TeamSocialCubit, TeamSocialState>(
          buildWhen: (previous, current) =>
              previous.stories != current.stories ||
              previous.isLoadingStories != current.isLoadingStories ||
              previous.isSubmittingStory != current.isSubmittingStory ||
              previous.storiesErrorMessage != current.storiesErrorMessage,
          builder: (context, state) {
            final grouped = <String, List<TeamStoryModel>>{};
            for (final story in state.stories) {
              grouped.putIfAbsent(story.teamId, () => []).add(story);
            }
            for (final stories in grouped.values) {
              stories.sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
            }
            final hasContent =
                publishableTeams.isNotEmpty ||
                grouped.isNotEmpty ||
                state.isLoadingStories ||
                state.storiesErrorMessage != null;
            if (!hasContent) return const SizedBox.shrink();

            final storyTeams = grouped.entries.toList()
              ..sort(
                (a, b) => b.value.first.createdAtUtc.compareTo(
                  a.value.first.createdAtUtc,
                ),
              );

            return Padding(
              padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      'teams.profile.stories_title'.tr(context: context),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    height: 92.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      children: [
                        if (state.storiesErrorMessage != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(end: 12.w),
                            child: SizedBox(
                              width: 190.w,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'common.unexpected_error'.tr(
                                      context: context,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  TextButton.icon(
                                    onPressed: () => context
                                        .read<TeamSocialCubit>()
                                        .loadStories(),
                                    icon: Icon(
                                      Icons.refresh_rounded,
                                      size: 16.r,
                                    ),
                                    label: Text(
                                      'common.retry'.tr(context: context),
                                    ),
                                    style: TextButton.styleFrom(
                                      minimumSize: Size(0, 36.h),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                      ),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (publishableTeams.isNotEmpty)
                          _TeamStoryBubble(
                            label: 'teams.profile.add_story'.tr(
                              context: context,
                            ),
                            imageUrl: publishableTeams.first.logoUrl,
                            colorHex: publishableTeams.first.teamColor,
                            isAdd: true,
                            isBusy: state.isSubmittingStory,
                            onTap: () =>
                                _selectTeamAndUpload(context, publishableTeams),
                          ),
                        for (final entry in storyTeams)
                          _TeamStoryBubble(
                            label: entry.value.first.teamName,
                            imageUrl: entry.value.first.teamLogoUrl,
                            isBusy: false,
                            onTap: () => _openStories(
                              context,
                              entry.value,
                              manageableTeamId:
                                  publishableTeams.any(
                                    (team) => team.id == entry.key,
                                  )
                                  ? entry.key
                                  : null,
                            ),
                          ),
                        if (state.isLoadingStories && storyTeams.isEmpty)
                          for (var i = 0; i < 3; i++)
                            Padding(
                              padding: EdgeInsetsDirectional.only(end: 12.w),
                              child: SizedBox(
                                width: 66.w,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 58.r,
                                      height: 58.r,
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.surfaceContainerHighest,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Container(
                                      width: 46.w,
                                      height: 8.h,
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _selectTeamAndUpload(
    BuildContext context,
    List<TeamSummaryModel> teams,
  ) async {
    final selected = teams.length == 1
        ? teams.single
        : await showModalBottomSheet<TeamSummaryModel>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            builder: (sheetContext) => SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 34.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            sheetContext,
                          ).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'teams.profile.story_choose_team'.tr(
                        context: sheetContext,
                      ),
                      style: Theme.of(sheetContext).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      'teams.profile.story_choose_team_hint'.tr(
                        context: sheetContext,
                      ),
                      style: Theme.of(sheetContext).textTheme.bodySmall
                          ?.copyWith(
                            color: Theme.of(
                              sheetContext,
                            ).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    SizedBox(height: 12.h),
                    for (final team in teams)
                      ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 2.w),
                        leading: _TeamStoryAvatar(
                          imageUrl: team.logoUrl,
                          colorHex: team.teamColor,
                          size: 44,
                          ring: false,
                        ),
                        title: Text(
                          team.name,
                          style: Theme.of(sheetContext).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(team.city),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: Theme.of(
                            sheetContext,
                          ).colorScheme.onSurfaceVariant,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(team),
                      ),
                  ],
                ),
              ),
            ),
          );
    if (selected == null || !context.mounted) return;

    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (image == null || !context.mounted) return;
    final bytes = await image.readAsBytes();
    if (!context.mounted) return;

    final success = await context.read<TeamSocialCubit>().createStory(
      selected.id,
      Uint8List.fromList(bytes),
    );
    if (!context.mounted) return;
    if (success) {
      AppTopSnackBar.showSuccess(
        context,
        'teams.profile.story_published'.tr(context: context),
      );
    } else {
      final message = context.read<TeamSocialCubit>().state.errorMessage;
      if (message != null) {
        AppTopSnackBar.showError(context, message.tr(context: context));
      }
    }
  }

  Future<void> _openStories(
    BuildContext context,
    List<TeamStoryModel> stories, {
    String? manageableTeamId,
  }) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.teamStories,
      arguments: TeamStoriesRouteArgs(
        stories: stories,
        initialIndex: 0,
        manageableTeamId: manageableTeamId,
      ),
    );
    if (context.mounted) await context.read<TeamSocialCubit>().loadStories();
  }
}

class _TeamStoryBubble extends StatelessWidget {
  const _TeamStoryBubble({
    required this.label,
    required this.imageUrl,
    required this.isBusy,
    required this.onTap,
    this.colorHex,
    this.isAdd = false,
  });

  final String label;
  final String? imageUrl;
  final String? colorHex;
  final bool isBusy;
  final bool isAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 12.w),
      child: SizedBox(
        width: 66.w,
        child: Column(
          children: [
            Semantics(
              button: true,
              label: label,
              child: InkWell(
                onTap: isBusy ? null : onTap,
                customBorder: const CircleBorder(),
                child: _TeamStoryAvatar(
                  imageUrl: imageUrl,
                  colorHex: colorHex,
                  isAdd: isAdd,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamStoryAvatar extends StatelessWidget {
  const _TeamStoryAvatar({
    required this.imageUrl,
    this.colorHex,
    this.size = 60,
    this.ring = true,
    this.isAdd = false,
  });

  final String? imageUrl;
  final String? colorHex;
  final double size;
  final bool ring;
  final bool isAdd;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = MediaUrl.resolve(imageUrl);
    final teamColor = colorHex == null
        ? AppColors.brandSurfaceRaised
        : AppColors.teamColorFromHex(colorHex);
    final inner = ClipOval(
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        padding: EdgeInsets.all(ring ? 3.r : 0),
        child: ClipOval(
          child: SizedBox.square(
            dimension: size.r - (ring ? 6.r : 0),
            child: resolvedUrl == null
                ? ColoredBox(
                    color: teamColor,
                    child: Icon(
                      isAdd ? Icons.groups_rounded : Icons.groups_2_rounded,
                      color: AppColors.white,
                      size: (size * .42).r,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: resolvedUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => ColoredBox(
                      color: teamColor,
                      child: Icon(
                        Icons.groups_rounded,
                        color: AppColors.white,
                        size: (size * .42).r,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );

    if (!ring) return inner;
    return Container(
      width: size.r,
      height: size.r,
      padding: EdgeInsets.all(2.5.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isAdd
              ? [AppColors.darkAccent, AppColors.primaryAction]
              : [AppColors.accentGold, AppColors.brandRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: inner,
    );
  }
}
