import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_action_message.dart';
import 'chat_message_actions_sheet.dart';
import 'chat_reaction_picker_widget.dart';
import 'chat_reply_preview_widget.dart';
import '../../../../core/styles/app_icons.dart';

class ChatActionMessageCardWidget extends StatelessWidget {
  const ChatActionMessageCardWidget({
    required this.action,
    required this.onTap,
    super.key,
  });

  final ChatActionMessage action;
  final ValueChanged<ChatActionMessage>? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isInvite = action.type == ChatActionMessageType.teamInvite;
    final isLegacy = action.type == ChatActionMessageType.legacy;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            isInvite ? AppIcons.userPlus : AppIcons.emojiEventsOutlined,
            color: colorScheme.primary,
            size: 28.r,
          ),
          SizedBox(height: 8.h),
          Text(
            isLegacy
                ? 'chat.action_legacy_title'.tr(context: context)
                : isInvite
                ? 'chat.action_invite_title'.tr(context: context)
                : 'chat.action_challenge_title'.tr(context: context),
            style: AppTextStyles.font15Bold.copyWith(
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
          Text(
            isLegacy
                ? 'chat.action_legacy_card'.tr(context: context)
                : isInvite
                ? 'chat.action_invite_card'.tr(context: context)
                : 'chat.action_challenge_card'.tr(context: context),
            style: AppTextStyles.font12Regular.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          if (!isLegacy)
            FilledButton(
              onPressed: onTap == null ? null : () => onTap!(action),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(42.h),
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              child: Text(
                'chat.action_open_team'.tr(context: context),
                style: AppTextStyles.font13SemiBold.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    required this.message,
    required this.locale,
    required this.onAction,
    this.replyMessage,
    this.onReplyPreviewTap,
    this.onActionMessageTap,
    this.isHighlighted = false,
    super.key,
  });

  final ChatMessageModel message;
  final ChatMessageModel? replyMessage;
  final String locale;
  final ValueChanged<ChatMessageAction> onAction;
  final VoidCallback? onReplyPreviewTap;
  final ValueChanged<ChatActionMessage>? onActionMessageTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final colorScheme = Theme.of(context).colorScheme;
    final bubbleColor = isMine ? colorScheme.primary : colorScheme.surface;
    final textColor = isMine ? colorScheme.onPrimary : colorScheme.onSurface;
    final mutedColor = isMine
        ? colorScheme.onPrimary.withValues(alpha: .72)
        : colorScheme.onSurfaceVariant;
    final actionMessage = ChatActionMessage.tryParse(message.body);

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () async {
          final action = await ChatMessageActionsSheet.show(context, message);
          if (action != null && context.mounted) onAction(action);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(maxWidth: 312.w),
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.fromLTRB(14.w, 11.h, 14.w, 9.h),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(19.r),
              topEnd: Radius.circular(19.r),
              bottomStart: Radius.circular(isMine ? 5.r : 19.r),
              bottomEnd: Radius.circular(isMine ? 19.r : 5.r),
            ),
            border: isHighlighted
                ? Border.all(color: AppColors.accentGold, width: 2.w)
                : null,
            boxShadow: [
              const BoxShadow(
                color: AppColors.navyShadow12,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
              if (isHighlighted)
                BoxShadow(
                  color: AppColors.accentGold.withValues(alpha: .38),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMine)
                Padding(
                  padding: EdgeInsets.only(bottom: 3.h),
                  child: Text(
                    message.senderName ?? 'chat.player_fallback'.tr(),
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: colorScheme.secondary,
                    ),
                  ),
                ),
              if (actionMessage != null)
                ChatActionMessageCardWidget(
                  action: actionMessage,
                  onTap: onActionMessageTap,
                )
              else ...[
                if (replyMessage != null)
                  ChatReplyPreviewWidget(
                    message: replyMessage!,
                    isMine: isMine,
                    onTap: onReplyPreviewTap ?? () {},
                  ),
                Text.rich(
                  _messageSpan(
                    textColor,
                    mentionColor: isMine
                        ? colorScheme.onPrimary.withValues(alpha: .9)
                        : colorScheme.secondary,
                  ),
                  textAlign: TextAlign.start,
                ),
              ],
              SizedBox(height: 4.h),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ChatReactionsRow(
                    reactions: [
                      for (final item in message.reactions)
                        (
                          reaction: item.reaction,
                          count: item.count,
                          reactedByMe: item.reactedByMe,
                        ),
                    ],
                  ),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            CairoTime.dayAndTime(message.createdAtUtc, locale),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.font10Regular.copyWith(
                              color: mutedColor,
                            ),
                          ),
                        ),
                        if (isMine) ...[
                          SizedBox(width: 5.w),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                onAction(const ChatMessageAction.seenBy()),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.doneAllRounded,
                                  size: 14.r,
                                  color: message.seenCount > 0
                                      ? const Color(0xFF38BDF8)
                                      : mutedColor,
                                ),
                                if (message.seenCount > 0) ...[
                                  SizedBox(width: 2.w),
                                  Text(
                                    '${message.seenCount}',
                                    style: AppTextStyles.font10Regular.copyWith(
                                      color: const Color(0xFF38BDF8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _messageSpan(Color textColor, {required Color mentionColor}) {
    final parts = RegExp(r'(@[^\s@]+)').allMatches(message.body);
    if (parts.isEmpty) {
      return TextSpan(
        text: message.body,
        style: AppTextStyles.font15Regular.copyWith(color: textColor),
      );
    }

    final children = <TextSpan>[];
    var cursor = 0;
    for (final part in parts) {
      if (part.start > cursor) {
        children.add(
          TextSpan(
            text: message.body.substring(cursor, part.start),
            style: AppTextStyles.font15Regular.copyWith(color: textColor),
          ),
        );
      }
      children.add(
        TextSpan(
          text: part.group(0),
          style: AppTextStyles.font15SemiBold.copyWith(color: mentionColor),
        ),
      );
      cursor = part.end;
    }
    if (cursor < message.body.length) {
      children.add(
        TextSpan(
          text: message.body.substring(cursor),
          style: AppTextStyles.font15Regular.copyWith(color: textColor),
        ),
      );
    }
    return TextSpan(children: children);
  }
}
