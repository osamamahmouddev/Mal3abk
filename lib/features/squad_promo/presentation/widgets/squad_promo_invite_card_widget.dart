import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/squad_promo_deep_link.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../cubit/squad_promo_cubit.dart';
import 'squad_promo_share_actions_widget.dart';

class SquadPromoInviteCardWidget extends StatelessWidget {
  const SquadPromoInviteCardWidget({
    required this.code,
    required this.shareBaseUrl,
    required this.isCreating,
    required this.message,
    super.key,
  });

  final String? code;
  final String shareBaseUrl;
  final bool isCreating;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'squad_promo.invite_title'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font16Bold,
          ),
          hSpace(8),
          Text(
            'squad_promo.invite_body'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Regular,
          ),
          hSpace(12),
          if (code case final code?)
            SquadPromoShareActionsWidget(
              link: SquadPromoDeepLink.share(shareBaseUrl, code),
            )
          else
            CustomButton(
              text: 'squad_promo.create_invite'.tr(context: context),
              isLoading: isCreating,
              onTap: () => context.read<SquadPromoCubit>().createInvite(),
            ),
          if (message case final message?) ...[
            hSpace(8),
            Text(
              message.tr(context: context),
              textAlign: TextAlign.center,
              style: AppTextStyles.font12Regular.copyWith(
                color: AppColors.redText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
