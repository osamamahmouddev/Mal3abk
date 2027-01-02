import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../routes/routes.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';
import 'brand_wordmark_widget.dart';
import 'custom_bottom_modal_widget.dart';

enum LoginRequiredAction { signIn, cancel }

/// Explains why sign-in is needed and lets the caller keep the current route
/// alive while login is shown above it.
class LoginRequiredBottomSheet {
  const LoginRequiredBottomSheet._();

  /// Shows the sheet and opens the matching sign-in mode when requested.
  /// Returns true when the user completed sign-in and the suspended route
  /// resumed with an authentication result.
  static Future<bool> requestSignIn(
    BuildContext context, {
    required String descriptionKey,
    bool isVenueLogin = false,
  }) async {
    final action = await show(context, descriptionKey: descriptionKey);
    if (action != LoginRequiredAction.signIn || !context.mounted) return false;
    final result = await Navigator.of(context).pushNamed<Object?>(
      AppRoutes.login,
      arguments: LoginRouteArguments(
        resumeCurrentRoute: true,
        isVenueLogin: isVenueLogin,
      ),
    );
    return result != null;
  }

  static Future<LoginRequiredAction?> show(
    BuildContext context, {
    required String descriptionKey,
  }) {
    return showModalBottomSheet<LoginRequiredAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => CustomBottomModalWidget(
        title: 'auth.login_required.title'.tr(context: sheetContext),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandWordmarkWidget(height: 42.h),
            hSpace(14),
            Text(
              descriptionKey.tr(context: sheetContext),
              textAlign: TextAlign.center,
              style: AppTextStyles.font14Regular.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        primaryActionText: 'auth.login_required.sign_in'.tr(
          context: sheetContext,
        ),
        secondaryActionText: 'auth.login_required.later'.tr(
          context: sheetContext,
        ),
        onPrimaryAction: () =>
            Navigator.of(sheetContext).pop(LoginRequiredAction.signIn),
        onSecondaryAction: () =>
            Navigator.of(sheetContext).pop(LoginRequiredAction.cancel),
      ),
    );
  }
}
