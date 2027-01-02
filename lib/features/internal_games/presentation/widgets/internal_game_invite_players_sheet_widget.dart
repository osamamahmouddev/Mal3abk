import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/internal_game_participant_model.dart';
import 'internal_game_attendee_avatar_widget.dart';

class InternalGameInvitePlayersSheetWidget extends StatefulWidget {
  const InternalGameInvitePlayersSheetWidget({
    required this.players,
    required this.onInvite,
    super.key,
  });

  final List<InternalGameParticipantModel> players;
  final Future<int?> Function(List<String> playerIds) onInvite;

  @override
  State<InternalGameInvitePlayersSheetWidget> createState() =>
      InternalGameInvitePlayersSheetWidgetState();
}

class InternalGameInvitePlayersSheetWidgetState
    extends State<InternalGameInvitePlayersSheetWidget> {
  final Set<String> selectedPlayerIds = {};
  bool isSubmitting = false;

  Future<void> submit() async {
    if (selectedPlayerIds.isEmpty) {
      AppTopSnackBar.showInfo(
        context,
        'internal_games.select_players_to_invite'.tr(context: context),
      );
      return;
    }

    setState(() => isSubmitting = true);
    final count = await widget.onInvite(selectedPlayerIds.toList());
    if (!mounted) return;
    if (count == null) {
      setState(() => isSubmitting = false);
      AppTopSnackBar.showError(
        context,
        'internal_games.invite_failed'.tr(context: context),
      );
      return;
    }
    Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(maxHeight: 0.74.sh),
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 18.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 38.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.person_add_alt_1_rounded,
                color: colorScheme.primary,
                size: 22.r,
              ),
              vSpace(8),
              Expanded(
                child: Text(
                  'internal_games.invite_players'.tr(context: context),
                  style: AppTextStyles.font18Bold,
                ),
              ),
              Text(
                NumberFormat.decimalPattern(
                  context.locale.languageCode,
                ).format(selectedPlayerIds.length),
                style: AppTextStyles.font14Bold.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          hSpace(5),
          Text(
            'internal_games.invite_players_hint'.tr(context: context),
            style: AppTextStyles.font12Regular.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          hSpace(14),
          if (widget.players.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 28.h),
              child: Text(
                'internal_games.no_players_to_invite'.tr(context: context),
                textAlign: TextAlign.center,
                style: AppTextStyles.font14Regular.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.players.length,
                separatorBuilder: (_, _) => hSpace(7),
                itemBuilder: (context, index) {
                  final player = widget.players[index];
                  final isSelected = selectedPlayerIds.contains(
                    player.playerId,
                  );
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 190),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary.withValues(
                              alpha: isDark ? 0.15 : 0.08,
                            )
                          : colorScheme.surfaceContainerHighest.withValues(
                              alpha: isDark ? 0.52 : 0.45,
                            ),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: isSubmitting
                          ? null
                          : () => setState(() {
                              if (isSelected) {
                                selectedPlayerIds.remove(player.playerId);
                              } else {
                                selectedPlayerIds.add(player.playerId);
                              }
                            }),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          12.w,
                          9.h,
                          8.w,
                          9.h,
                        ),
                        child: Row(
                          children: [
                            InternalGameAttendeeAvatarWidget(
                              player: player,
                              size: 42.r,
                            ),
                            vSpace(10),
                            Expanded(
                              child: Text(
                                player.playerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.font14SemiBold,
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 190),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                key: ValueKey(isSelected),
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                                size: 23.r,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          hSpace(14),
          CustomButton(
            text: 'internal_games.send_invites'.tr(context: context),
            icon: Transform.flip(
              key: const ValueKey('internal_game_send_icon_direction'),
              flipX: Directionality.of(context) == ui.TextDirection.rtl,
              child: Icon(Icons.send_rounded, size: 17.r),
            ),
            enabled: !isSubmitting && widget.players.isNotEmpty,
            isLoading: isSubmitting,
            onTap: submit,
          ),
        ],
      ),
    );
  }
}
