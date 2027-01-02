import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatQuickActionsWidget extends StatelessWidget {
  const ChatQuickActionsWidget({
    required this.isDirect,
    this.onChallenge,
    this.onInvitePlayer,
    super.key,
  });

  final bool isDirect;
  final VoidCallback? onChallenge;
  final VoidCallback? onInvitePlayer;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.12),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Material(
          key: ValueKey(isDirect ? 'challenge-action' : 'invite-action'),
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18.r),
          child: InkWell(
            onTap: isDirect ? onChallenge : onInvitePlayer,
            borderRadius: BorderRadius.circular(18.r),
            child: Padding(
              padding: EdgeInsets.all(12.r),
              child: Row(
                children: [
                  Container(
                    width: 44.r,
                    height: 44.r,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isDirect
                          ? AppIcons.emojiEventsOutlined
                          : AppIcons.userPlus,
                      color: colorScheme.primary,
                      size: 23.r,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isDirect
                              ? 'chat.request_challenge'.tr(context: context)
                              : 'chat.request_player'.tr(context: context),
                          style: AppTextStyles.font14Bold.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          isDirect
                              ? 'chat.request_challenge_hint'.tr(
                                  context: context,
                                )
                              : 'chat.request_player_hint'.tr(context: context),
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
      ),
    );
  }
}
