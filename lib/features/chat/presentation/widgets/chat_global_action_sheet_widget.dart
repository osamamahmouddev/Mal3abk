import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/chat_action_message.dart';

class ChatGlobalActionSheetWidget extends StatelessWidget {
  const ChatGlobalActionSheetWidget({required this.onSelected, super.key});

  final ValueChanged<ChatActionMessageType> onSelected;

  static Future<void> show({
    required BuildContext context,
    required ValueChanged<ChatActionMessageType> onSelected,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => ChatGlobalActionSheetWidget(onSelected: onSelected),
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 18.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'chat.action_message_title'.tr(context: context),
              style: AppTextStyles.font20Bold.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'chat.action_message_subtitle'.tr(context: context),
              style: AppTextStyles.font13Regular.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 14.h),
            ChatGlobalActionOptionWidget(
              icon: AppIcons.userPlus,
              title: 'chat.action_invite_title'.tr(context: context),
              subtitle: 'chat.action_invite_subtitle'.tr(context: context),
              onTap: () {
                Navigator.of(context).pop();
                onSelected(ChatActionMessageType.teamInvite);
              },
            ),
            ChatGlobalActionOptionWidget(
              icon: AppIcons.emojiEventsOutlined,
              title: 'chat.action_challenge_title'.tr(context: context),
              subtitle: 'chat.action_challenge_subtitle'.tr(context: context),
              onTap: () {
                Navigator.of(context).pop();
                onSelected(ChatActionMessageType.teamChallenge);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ChatGlobalActionOptionWidget extends StatelessWidget {
  const ChatGlobalActionOptionWidget({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              children: [
                Icon(icon, color: colorScheme.primary, size: 25.r),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.font15Bold.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        subtitle,
                        style: AppTextStyles.font12Regular.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  AppIcons.arrowForwardIosRounded,
                  color: colorScheme.onSurfaceVariant,
                  size: 18.r,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
