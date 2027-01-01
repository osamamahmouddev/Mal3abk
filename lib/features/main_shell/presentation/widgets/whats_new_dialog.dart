import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

/// The release highlights shown after a new app version is opened for the
/// first time. The dialog deliberately owns its two-step animation so it can
/// be opened from the shell without adding another Cubit for static content.
class WhatsNewDialog extends StatefulWidget {
  const WhatsNewDialog({super.key});

  /// Bump the suffix when publishing a new set of release highlights.
  static const storageKey = 'whats_new_seen_1_1_4_25';

  static Future<void> show(BuildContext context) => showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'whats_new.dismiss'.tr(context: context),
    barrierColor: AppColors.brandSurface.withValues(alpha: 0.72),
    transitionDuration: AppAnimations.base,
    pageBuilder: (_, _, _) => const WhatsNewDialog(),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppAnimations.standard,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );

  @override
  State<WhatsNewDialog> createState() => _WhatsNewDialogState();
}

class _WhatsNewDialogState extends State<WhatsNewDialog> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? colors.onSurface : AppColors.textPrimary;
    final mutedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 18.h),
        child: AnimatedSize(
          duration: AppAnimations.duration(context, AppAnimations.base),
          curve: AppAnimations.standard,
          child: AnimatedSwitcher(
            duration: AppAnimations.duration(context, AppAnimations.base),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _showDetails
                ? _DetailsView(
                    key: const ValueKey('details'),
                    titleColor: titleColor,
                    mutedColor: mutedColor,
                    onClose: () => Navigator.of(context).pop(),
                  )
                : _IntroView(
                    key: const ValueKey('intro'),
                    titleColor: titleColor,
                    mutedColor: mutedColor,
                    onShowDetails: () => setState(() => _showDetails = true),
                    onSkip: () => Navigator.of(context).pop(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView({
    required this.titleColor,
    required this.mutedColor,
    required this.onShowDetails,
    required this.onSkip,
    super.key,
  });

  final Color titleColor;
  final Color mutedColor;
  final VoidCallback onShowDetails;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.topEnd,
          child: IconButton(
            onPressed: onSkip,
            icon: const Icon(Icons.close_rounded),
            tooltip: 'common.close'.tr(context: context),
          ),
        ),
        SizedBox(
          width: 124.r,
          height: 124.r,
          child: Lottie.asset(
            'assets/animations/soccer_empty_state.json',
            repeat: true,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          'whats_new.title'.tr(context: context),
          textAlign: TextAlign.center,
          style: AppTextStyles.font24Bold.copyWith(color: titleColor),
        ),
        SizedBox(height: 8.h),
        Text(
          'whats_new.subtitle'.tr(context: context),
          textAlign: TextAlign.center,
          style: AppTextStyles.font14Regular.copyWith(color: mutedColor),
        ),
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onShowDetails,
            child: Text('whats_new.show_updates'.tr(context: context)),
          ),
        ),
        TextButton(
          onPressed: onSkip,
          child: Text('whats_new.later'.tr(context: context)),
        ),
      ],
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({
    required this.titleColor,
    required this.mutedColor,
    required this.onClose,
    super.key,
  });

  final Color titleColor;
  final Color mutedColor;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final updates = [
      (
        'sports_soccer_rounded',
        'whats_new.internal_games_title',
        'whats_new.internal_games_body',
      ),
      (
        'dark_mode_rounded',
        'whats_new.dark_mode_title',
        'whats_new.dark_mode_body',
      ),
      (
        'bolt_rounded',
        'whats_new.performance_title',
        'whats_new.performance_body',
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'whats_new.title'.tr(context: context),
                style: AppTextStyles.font21Bold.copyWith(color: titleColor),
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
              tooltip: 'common.close'.tr(context: context),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          'whats_new.details_subtitle'.tr(context: context),
          style: AppTextStyles.font14Regular.copyWith(color: mutedColor),
        ),
        SizedBox(height: 18.h),
        for (final update in updates) ...[
          _UpdateTile(
            icon: switch (update.$1) {
              'dark_mode_rounded' => Icons.dark_mode_rounded,
              'bolt_rounded' => Icons.bolt_rounded,
              _ => Icons.sports_soccer_rounded,
            },
            title: update.$2.tr(context: context),
            body: update.$3.tr(context: context),
            titleColor: titleColor,
            bodyColor: mutedColor,
            accent: colors.primary,
          ),
          SizedBox(height: 10.h),
        ],
        SizedBox(height: 8.h),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onClose,
            child: Text('common.got_it'.tr(context: context)),
          ),
        ),
      ],
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.titleColor,
    required this.bodyColor,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color titleColor;
  final Color bodyColor;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 25.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.font15Bold.copyWith(color: titleColor),
                ),
                SizedBox(height: 3.h),
                Text(
                  body,
                  style: AppTextStyles.font13Regular.copyWith(color: bodyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
