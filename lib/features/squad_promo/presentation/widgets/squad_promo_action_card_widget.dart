import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';

/// One sentence and the next step: no team yet, or progress that did not load.
class SquadPromoActionCardWidget extends StatelessWidget {
  const SquadPromoActionCardWidget({
    required this.messageKey,
    required this.actionKey,
    required this.onAction,
    super.key,
  });

  final String messageKey;
  final String actionKey;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            messageKey.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Regular,
          ),
          hSpace(12),
          CustomButton(
            text: actionKey.tr(context: context),
            type: CustomButtonType.outline,
            height: 44.h,
            onTap: onAction,
          ),
        ],
      ),
    );
  }
}
