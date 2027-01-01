import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../cubit/squad_promo_cubit.dart';

class SquadPromoInviteCardWidget extends StatelessWidget {
  const SquadPromoInviteCardWidget({
    required this.code,
    required this.shareBaseUrl,
    required this.message,
    super.key,
  });

  final String? code;
  final String shareBaseUrl;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        children: [
          Text(
            'squad_promo.invite_title'.tr(context: context),
            style: AppTextStyles.font16Bold,
          ),
          hSpace(8),
          Text(
            'squad_promo.invite_body'.tr(context: context),
            textAlign: TextAlign.center,
            style: AppTextStyles.font14Regular,
          ),
          hSpace(12),
          if (code == null)
            CustomButton(
              text: 'squad_promo.create_invite'.tr(context: context),
              onTap: () => context.read<SquadPromoCubit>().createInvite(),
            )
          else
            CustomButton(
              text: 'squad_promo.share_invite'.tr(context: context),
              onTap: () async {
                final baseUrl = shareBaseUrl.replaceAll(RegExp(r'/$'), '');
                final uri = Uri.parse('$baseUrl/squad-promo/$code');
                try {
                  await SharePlus.instance.share(
                    ShareParams(
                      uri: uri,
                      text: 'squad_promo.share_text'.tr(context: context),
                    ),
                  );
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'squad_promo.share_failed'.tr(context: context),
                      ),
                    ),
                  );
                }
              },
            ),
          if (message != null) ...[
            hSpace(8),
            Text(
              message!.tr(context: context),
              style: AppTextStyles.font12Regular.copyWith(
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
