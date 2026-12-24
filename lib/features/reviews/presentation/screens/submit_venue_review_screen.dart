import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';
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

class _SubmitVenueReviewScreenState extends State<SubmitVenueReviewScreen> {
  int rating = 0;
  final comment = TextEditingController();
  bool sending = false;
  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String t(String key, [List<String>? args]) =>
        'explore.venue.review.$key'.tr(context: context, args: args);
    final lang = context.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        title: Text(t('title'), style: AppTextStyles.font18SemiBold),
        centerTitle: true,
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
        child: CustomButton(
          text: t('submit'),
          isLoading: sending,
          onTap: _submit,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          Text(widget.venueName, style: AppTextStyles.font18Bold),
          hSpace(6),
          Text(
            t('hint'),
            style: AppTextStyles.font14Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          hSpace(20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Flexible(
                  child: IconButton(
                    tooltip: t('star', [i.toLocalizedDigits(lang)]),
                    onPressed: sending
                        ? null
                        : () => setState(() => rating = i),
                    icon: Icon(
                      i <= rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.goldDark,
                      size: 40.r,
                    ),
                  ),
                ),
            ],
          ),
          hSpace(20),
          TextField(
            controller: comment,
            enabled: !sending,
            maxLength: 500,
            minLines: 4,
            maxLines: 6,
            style: AppTextStyles.font14Regular.copyWith(
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: t('comment'),
              filled: true,
              fillColor: AppColors.white,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.borderInput),
                borderRadius: BorderRadius.circular(12.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: AppColors.brandNavy),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (sending) return;
    if (rating == 0) {
      AppTopSnackBar.showError(
        context,
        'explore.venue.review.pick_stars'.tr(context: context),
      );
      return;
    }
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
        AppTopSnackBar.showSuccess(
          context,
          'explore.venue.review.sent'.tr(context: context),
        );
        Navigator.pop(context, true);
      case ApiFailure(failure: final failure):
        setState(() => sending = false);
        AppTopSnackBar.showError(context, failure.message.tr(context: context));
    }
  }
}
