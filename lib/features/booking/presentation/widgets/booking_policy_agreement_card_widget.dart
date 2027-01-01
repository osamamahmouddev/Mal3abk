import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_checkbox_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_skeleton_widget.dart';
import '../../../explore/data/models/public_deposit_policy_model.dart';
import '../../../explore/presentation/widgets/deposit_policy_text.dart';

class BookingPolicyAgreementCardWidget extends StatelessWidget {
  const BookingPolicyAgreementCardWidget({
    required this.agreedToPolicy,
    required this.onChanged,
    this.policy,
    this.isPolicyLoading = false,
    this.policySummary = const [],
    super.key,
  });

  final bool agreedToPolicy;
  final ValueChanged<bool> onChanged;

  /// The venue's own policy, and the summary sent with the price for when it
  /// could not be loaded.
  final PublicDepositPolicyModel? policy;
  final bool isPolicyLoading;
  final List<String> policySummary;

  @override
  Widget build(BuildContext context) {
    final ruleStyle = AppTextStyles.font13Regular.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    final rules = switch (policy) {
      final policy? => [
        policy.refundText(context),
        policy.noShowText(context),
        policy.lateArrivalText(context),
      ],
      _ when policySummary.isNotEmpty => policySummary,
      _ => ['explore.venue.policy_standard'.tr(context: context)],
    };

    return CustomCardWidget(
      padding: EdgeInsets.fromLTRB(18.w, 11.h, 18.w, 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'booking.policy_title'.tr(context: context),
            style: AppTextStyles.font15Bold,
          ),
          if (isPolicyLoading)
            for (var i = 0; i < 3; i++) ...[
              hSpace(10),
              CustomSkeletonWidget(height: 16.h, width: double.infinity),
            ]
          else
            for (final rule in rules) ...[
              hSpace(10),
              Text('• $rule', style: ruleStyle),
            ],
          hSpace(14),
          GestureDetector(
            onTap: () => onChanged(!agreedToPolicy),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                AppCheckboxWidget(value: agreedToPolicy),
                vSpace(8),
                Expanded(
                  child: Text(
                    'booking.agree_policy'.tr(context: context),
                    style: AppTextStyles.font14SemiBold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
