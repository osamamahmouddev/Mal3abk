import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_participant_model.dart';
import 'internal_game_attendee_avatar_widget.dart';

class InternalGameInvitePlayersSheetWidget extends StatefulWidget {
  const InternalGameInvitePlayersSheetWidget({
    required this.game,
    required this.players,
    required this.onInvite,
    super.key,
  });

  final InternalGameModel game;
  final List<InternalGameParticipantModel> players;
  final Future<int?> Function(List<String> playerIds) onInvite;

  @override
  State<InternalGameInvitePlayersSheetWidget> createState() =>
      InternalGameInvitePlayersSheetWidgetState();
}

class InternalGameInvitePlayersSheetWidgetState
    extends State<InternalGameInvitePlayersSheetWidget> {
  final Set<String> selectedPlayerIds = {};
  final Set<String> invitedPlayerIds = {};
  final TextEditingController searchController = TextEditingController();
  Timer? successTimer;
  String searchQuery = '';
  int sentInvitationCount = 0;
  bool isSubmitting = false;
  bool showSentState = false;

  @override
  void dispose() {
    successTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  List<InternalGameParticipantModel> get visiblePlayers {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return widget.players;
    return widget.players
        .where((player) => player.playerName.toLowerCase().contains(query))
        .toList(growable: false);
  }

  bool canSelect(InternalGameParticipantModel player) =>
      player.attendance == null && !invitedPlayerIds.contains(player.playerId);

  int get comingCount =>
      widget.game.participants.where((player) => player.attendance == 1).length;

  void togglePlayer(InternalGameParticipantModel player) {
    if (isSubmitting || !canSelect(player)) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (!selectedPlayerIds.add(player.playerId)) {
        selectedPlayerIds.remove(player.playerId);
      }
      showSentState = false;
    });
  }

  Future<void> submit() async {
    if (selectedPlayerIds.isEmpty || isSubmitting) return;
    final requestedIds = selectedPlayerIds.toList(growable: false);
    setState(() => isSubmitting = true);

    final count = await widget.onInvite(requestedIds);
    if (!mounted) return;
    if (count == null) {
      setState(() => isSubmitting = false);
      AppTopSnackBar.showError(
        context,
        'internal_games.invite_failed'.tr(context: context),
      );
      return;
    }

    if (count == 0) {
      setState(() => isSubmitting = false);
      AppTopSnackBar.showInfo(
        context,
        'internal_games.no_new_invites'.tr(context: context),
      );
      return;
    }

    setState(() {
      sentInvitationCount += count;
      invitedPlayerIds.addAll(requestedIds);
      selectedPlayerIds.clear();
      isSubmitting = false;
      showSentState = true;
    });
    successTimer?.cancel();
    successTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => showSentState = false);
    });
  }

  void close() {
    Navigator.of(
      context,
    ).pop<int?>(sentInvitationCount > 0 ? sentInvitationCount : null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final headingColor = colors.onSurface;
    final mutedColor = colors.onSurfaceVariant;
    final selectedCount = selectedPlayerIds.length;
    final dateLabel = CairoTime.dayAndTime(
      widget.game.startsAtUtc,
      context.locale.languageCode,
    );
    final subtitle = [
      dateLabel,
      if (widget.game.location?.trim().isNotEmpty == true)
        widget.game.location!.trim(),
    ].join(' · ');

    return Container(
      height: 0.91.sh,
      padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 14.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              tooltip: 'common.close'.tr(context: context),
              onPressed: close,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close_rounded, color: headingColor),
            ),
          ),
          _InviteHeroIcon(color: colors.primary),
          hSpace(8),
          Text(
            'internal_games.invite_screen_title'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font18Bold.copyWith(color: headingColor),
          ),
          hSpace(4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font12Regular.copyWith(color: mutedColor),
          ),
          hSpace(14),
          Expanded(
            child: Container(
              padding: EdgeInsets.fromLTRB(14.w, 13.h, 14.w, 10.h),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'internal_games.invite_squad'.tr(context: context),
                          style: AppTextStyles.font15Bold.copyWith(
                            color: headingColor,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOutBack,
                        child: _CountPill(
                          key: ValueKey('$selectedCount-$comingCount'),
                          text: selectedCount > 0
                              ? 'internal_games.invite_selected_count'.tr(
                                  context: context,
                                  args: [
                                    NumberFormat.decimalPattern(
                                      context.locale.languageCode,
                                    ).format(selectedCount),
                                  ],
                                )
                              : 'internal_games.invite_coming_count'.tr(
                                  context: context,
                                  args: [
                                    NumberFormat.decimalPattern(
                                      context.locale.languageCode,
                                    ).format(comingCount),
                                  ],
                                ),
                          color: selectedCount > 0
                              ? colors.primary
                              : AppColors.successGreen,
                        ),
                      ),
                    ],
                  ),
                  hSpace(10),
                  _InviteSearchField(
                    controller: searchController,
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                  hSpace(12),
                  Expanded(
                    child: visiblePlayers.isEmpty
                        ? Center(
                            child: Text(
                              searchQuery.trim().isEmpty
                                  ? 'internal_games.invite_empty'.tr(
                                      context: context,
                                    )
                                  : 'internal_games.invite_no_results'.tr(
                                      context: context,
                                    ),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.font13Regular.copyWith(
                                color: mutedColor,
                              ),
                            ),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.only(bottom: 4.h),
                            itemCount: visiblePlayers.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  mainAxisSpacing: 8.h,
                                  crossAxisSpacing: 4.w,
                                  childAspectRatio: 0.55,
                                ),
                            itemBuilder: (context, index) {
                              final player = visiblePlayers[index];
                              return _InvitePlayerTile(
                                player: player,
                                selected: selectedPlayerIds.contains(
                                  player.playerId,
                                ),
                                invited: invitedPlayerIds.contains(
                                  player.playerId,
                                ),
                                canSelect: canSelect(player),
                                onTap: () => togglePlayer(player),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
          hSpace(12),
          CustomButton(
            text: showSentState
                ? 'internal_games.invite_sent_button'.tr(context: context)
                : selectedCount > 0
                ? 'internal_games.invite_send_count'.tr(
                    context: context,
                    args: [
                      NumberFormat.decimalPattern(
                        context.locale.languageCode,
                      ).format(selectedCount),
                    ],
                  )
                : 'internal_games.invite_select_prompt'.tr(context: context),
            enabled: !isSubmitting && selectedCount > 0,
            isLoading: isSubmitting,
            height: 54.h,
            borderRadius: 18,
            onTap: submit,
          ),
        ],
      ),
    );
  }
}

class _InviteHeroIcon extends StatelessWidget {
  const _InviteHeroIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.center,
    child: SizedBox(
      width: 62.r,
      height: 62.r,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Container(
              key: const ValueKey('internal-game-invite-hero-circle'),
              width: 58.r,
              height: 58.r,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(
                Icons.sports_soccer_rounded,
                key: const ValueKey('internal-game-invite-hero-ball'),
                size: 30.r,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
          Positioned(
            right: -1.r,
            bottom: -1.r,
            child: Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                color: AppColors.successGreen,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                key: const ValueKey('internal-game-invite-hero-check'),
                size: 14.r,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.text, required this.color, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.17),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Text(
      text,
      style: AppTextStyles.font11Bold.copyWith(color: color),
      maxLines: 1,
    ),
  );
}

class _InviteSearchField extends StatelessWidget {
  const _InviteSearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'internal_games.invite_search_hint'.tr(context: context),
        hintStyle: AppTextStyles.font13Regular.copyWith(
          color: colors.onSurfaceVariant,
        ),
        prefixIcon: Icon(Icons.search_rounded, color: colors.onSurfaceVariant),
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 13.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22.r),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22.r),
          borderSide: BorderSide(color: colors.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _InvitePlayerTile extends StatelessWidget {
  const _InvitePlayerTile({
    required this.player,
    required this.selected,
    required this.invited,
    required this.canSelect,
    required this.onTap,
  });

  final InternalGameParticipantModel player;
  final bool selected;
  final bool invited;
  final bool canSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = invited
        ? 'internal_games.invite_pending'.tr(context: context)
        : switch (player.attendance) {
            1 => 'internal_games.invite_coming'.tr(context: context),
            2 => 'internal_games.invite_tentative'.tr(context: context),
            3 => 'internal_games.invite_declined'.tr(context: context),
            _ => 'internal_games.invite_pending'.tr(context: context),
          };
    final statusColor = player.attendance == 1 && !invited
        ? AppColors.successGreen
        : colors.onSurfaceVariant;
    final ringColor = selected
        ? colors.primary
        : player.attendance == 1 && !invited
        ? AppColors.successGreen
        : colors.outlineVariant;
    final label = player.playerName.trim().isEmpty
        ? '—'
        : player.playerName.trim();

    return Semantics(
      button: canSelect,
      selected: selected,
      label: '$label, $status',
      child: GestureDetector(
        onTap: canSelect ? onTap : null,
        child: Opacity(
          opacity: canSelect || selected ? 1 : 0.78,
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 170),
                child: Container(
                  key: ValueKey('$status-$selected'),
                  constraints: BoxConstraints(minWidth: 40.w, maxWidth: 76.w),
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.font10Bold.copyWith(
                      color: statusColor,
                    ),
                  ),
                ),
              ),
              hSpace(3),
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 58.r,
                      height: 58.r,
                      padding: EdgeInsets.all(2.5.r),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ringColor,
                          width: selected ? 2.6 : 2,
                        ),
                      ),
                      child: InternalGameAttendeeAvatarWidget(
                        player: player,
                        size: 52.r,
                      ),
                    ),
                    if (selected)
                      PositionedDirectional(
                        end: -2.r,
                        bottom: -1.r,
                        child: Container(
                          width: 20.r,
                          height: 20.r,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surfaceContainerHigh,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13.r,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              hSpace(5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.font11Bold.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
