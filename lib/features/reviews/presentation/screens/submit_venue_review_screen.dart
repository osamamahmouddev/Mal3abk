import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';
import '../../data/repos/reviews_repo.dart';

class SubmitVenueReviewScreen extends StatefulWidget {
  const SubmitVenueReviewScreen({
    required this.venueId,
    required this.bookingId,
    required this.venueName,
    super.key,
  });

  final String venueId;
  final String bookingId;
  final String venueName;

  @override
  State<SubmitVenueReviewScreen> createState() =>
      _SubmitVenueReviewScreenState();
}

class _SubmitVenueReviewScreenState extends State<SubmitVenueReviewScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController comment = TextEditingController();
  final FocusNode commentFocus = FocusNode();
  late final AnimationController entryController;
  late final Animation<double> headerEntry;
  late final Animation<double> ratingEntry;
  late final Animation<double> commentEntry;
  late final Animation<double> submitEntry;
  int rating = 0;
  bool sending = false;
  bool hasStartedEntry = false;

  @override
  void initState() {
    super.initState();
    entryController = AnimationController(
      vsync: this,
      duration: AppAnimations.slow,
    );
    headerEntry = CurvedAnimation(
      parent: entryController,
      curve: const Interval(0, 0.55, curve: AppAnimations.emphasizedDecelerate),
    );
    ratingEntry = CurvedAnimation(
      parent: entryController,
      curve: const Interval(
        0.12,
        0.68,
        curve: AppAnimations.emphasizedDecelerate,
      ),
    );
    commentEntry = CurvedAnimation(
      parent: entryController,
      curve: const Interval(
        0.24,
        0.82,
        curve: AppAnimations.emphasizedDecelerate,
      ),
    );
    submitEntry = CurvedAnimation(
      parent: entryController,
      curve: const Interval(0.38, 1, curve: AppAnimations.emphasizedDecelerate),
    );
    commentFocus.addListener(_handleFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (hasStartedEntry) return;
    hasStartedEntry = true;
    if (AppAnimations.isReduced(context)) {
      entryController.value = 1;
    } else {
      entryController.forward();
    }
  }

  @override
  void dispose() {
    commentFocus.removeListener(_handleFocusChange);
    commentFocus.dispose();
    comment.dispose();
    entryController.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dialogMaxHeight = MediaQuery.sizeOf(context).height * 0.84;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 24.h),
      backgroundColor: AppColors.cardBackground,
      surfaceTintColor: AppColors.cardBackground,
      elevation: 20,
      shadowColor: AppColors.navyShadow30,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480.w,
          maxHeight: dialogMaxHeight,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeTransition(
                opacity: headerEntry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(headerEntry),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'reviews.submit.dismiss'.tr(context: context),
                        onPressed: sending
                            ? null
                            : () => Navigator.pop(context),
                        icon: const Icon(AppIcons.close),
                        color: AppColors.textMuted,
                      ),
                      Expanded(
                        child: Text(
                          'reviews.submit.title'.tr(context: context),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font18Bold.copyWith(
                            color: AppColors.navyText,
                          ),
                        ),
                      ),
                      SizedBox(width: 48.w),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              FadeTransition(
                opacity: headerEntry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(headerEntry),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.borderCard),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38.r,
                          height: 38.r,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: SoccerBallIconWidget(size: 20.r),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            widget.venueName,
                            style: AppTextStyles.font15SemiBold.copyWith(
                              color: AppColors.navyText,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              FadeTransition(
                opacity: ratingEntry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.14),
                    end: Offset.zero,
                  ).animate(ratingEntry),
                  child: Column(
                    children: [
                      Text(
                        'reviews.submit.help'.tr(context: context),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.font14Regular.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var value = 1; value <= 5; value++)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 3.w),
                              child: AnimatedScale(
                                scale: rating == value ? 1.14 : 1,
                                duration: AppAnimations.duration(
                                  context,
                                  AppAnimations.fast,
                                ),
                                curve: AppAnimations.spring,
                                child: Material(
                                  color: AppColors.transparent,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: sending
                                        ? null
                                        : () {
                                            FocusScope.of(context).unfocus();
                                            setState(() => rating = value);
                                          },
                                    child: AnimatedContainer(
                                      duration: AppAnimations.duration(
                                        context,
                                        AppAnimations.base,
                                      ),
                                      curve: AppAnimations.standard,
                                      width: 48.r,
                                      height: 48.r,
                                      decoration: BoxDecoration(
                                        color: rating >= value
                                            ? AppColors.goldLight
                                            : AppColors.transparent,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: AnimatedSwitcher(
                                          duration: AppAnimations.duration(
                                            context,
                                            AppAnimations.base,
                                          ),
                                          switchInCurve: AppAnimations
                                              .emphasizedDecelerate,
                                          switchOutCurve: AppAnimations
                                              .emphasizedAccelerate,
                                          transitionBuilder:
                                              (child, animation) =>
                                                  ScaleTransition(
                                                    scale: animation,
                                                    child: RotationTransition(
                                                      turns: Tween<double>(
                                                        begin: 0.82,
                                                        end: 1,
                                                      ).animate(animation),
                                                      child: child,
                                                    ),
                                                  ),
                                          child: Icon(
                                            rating >= value
                                                ? AppIcons.star
                                                : AppIcons.starBorder,
                                            key: ValueKey(rating >= value),
                                            color: AppColors.accentGold,
                                            size: 29.r,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      AnimatedSwitcher(
                        duration: AppAnimations.duration(
                          context,
                          AppAnimations.base,
                        ),
                        child: Text(
                          rating == 0
                              ? 'reviews.submit.choose_rating'.tr(
                                  context: context,
                                )
                              : 'reviews.submit.rating_selected'.tr(
                                  context: context,
                                  args: [rating.toString()],
                                ),
                          key: ValueKey(rating),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font12Medium.copyWith(
                            color: rating == 0
                                ? AppColors.textMuted
                                : AppColors.goldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              FadeTransition(
                opacity: commentEntry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(commentEntry),
                  child: AnimatedContainer(
                    duration: AppAnimations.duration(
                      context,
                      AppAnimations.base,
                    ),
                    curve: AppAnimations.standard,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: commentFocus.hasFocus
                            ? AppColors.navyText
                            : AppColors.borderCard,
                        width: commentFocus.hasFocus ? 1.6 : 1,
                      ),
                      boxShadow: commentFocus.hasFocus
                          ? AppShadows.card
                          : const [],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: comment,
                          focusNode: commentFocus,
                          maxLength: 500,
                          maxLines: 4,
                          minLines: 3,
                          style: AppTextStyles.font14Regular.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'reviews.submit.comment_hint'.tr(
                              context: context,
                            ),
                            labelStyle: AppTextStyles.font13Regular.copyWith(
                              color: commentFocus.hasFocus
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            ),
                            alignLabelWithHint: true,
                            border: InputBorder.none,
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        SizedBox(height: 4.h),
                        AnimatedOpacity(
                          opacity: comment.text.isEmpty ? 0.65 : 1,
                          duration: AppAnimations.duration(
                            context,
                            AppAnimations.fast,
                          ),
                          child: Text(
                            '${comment.text.length} / 500',
                            textAlign: TextAlign.end,
                            style: AppTextStyles.font11Regular.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              FadeTransition(
                opacity: submitEntry,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.18),
                    end: Offset.zero,
                  ).animate(submitEntry),
                  child: AnimatedScale(
                    scale: rating == 0 ? 0.98 : 1,
                    duration: AppAnimations.duration(
                      context,
                      AppAnimations.fast,
                    ),
                    curve: AppAnimations.spring,
                    child: SizedBox(
                      width: double.infinity,
                      height: 54.h,
                      child: FilledButton(
                        onPressed: rating == 0 || sending ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandRed,
                          disabledBackgroundColor: Theme.of(
                            context,
                          ).scaffoldBackgroundColor,
                          foregroundColor: AppColors.white,
                          disabledForegroundColor: AppColors.textMuted,
                          elevation: rating == 0 ? 0 : 5,
                          shadowColor: AppColors.redShadow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: AppAnimations.duration(
                            context,
                            AppAnimations.fast,
                          ),
                          child: sending
                              ? SizedBox(
                                  key: const ValueKey('sending'),
                                  width: 22.r,
                                  height: 22.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.white,
                                  ),
                                )
                              : Text(
                                  'reviews.submit.send'.tr(context: context),
                                  key: const ValueKey('send'),
                                  style: AppTextStyles.font15Bold.copyWith(
                                    color: rating == 0
                                        ? AppColors.textMuted
                                        : AppColors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => sending = true);
    final result = await context.read<ReviewsRepo>().submitVenueReview(
      venueId: widget.venueId,
      bookingId: widget.bookingId,
      rating: rating,
      comment: comment.text.trim().isEmpty ? null : comment.text.trim(),
    );
    if (!mounted) return;
    switch (result) {
      case Success():
        AppTopSnackBar.showSuccess(context, 'reviews.submit.success'.tr());
        Navigator.pop(context, true);
      case ApiFailure(failure: final failure):
        setState(() => sending = false);
        AppTopSnackBar.showError(context, failure.message);
    }
  }
}
