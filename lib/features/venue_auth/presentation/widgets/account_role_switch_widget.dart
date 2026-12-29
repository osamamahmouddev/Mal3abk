import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import 'account_role_switch_tab_widget.dart';

/// Picks who is signing in: a player (phone code) or a venue owner/staff
/// member (email and password).
class AccountRoleSwitchWidget extends StatelessWidget {
  const AccountRoleSwitchWidget({
    required this.isOwner,
    required this.onChanged,
    super.key,
  });

  final bool isOwner;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: 'venue_auth.role.label'.tr(context: context),
      child: Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedAlign(
                  duration: AppAnimations.duration(context, AppAnimations.base),
                  curve: AppAnimations.standard,
                  alignment: isOwner
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.brandPrimaryLight
                            : AppColors.brandNavy,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.16),
                            blurRadius: 8.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: AccountRoleSwitchTabWidget(
                    label: 'venue_auth.role.player'.tr(context: context),
                    selected: !isOwner,
                    onTap: () => onChanged(false),
                  ),
                ),
                Expanded(
                  child: AccountRoleSwitchTabWidget(
                    label: 'venue_auth.role.owner'.tr(context: context),
                    selected: isOwner,
                    onTap: () => onChanged(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
