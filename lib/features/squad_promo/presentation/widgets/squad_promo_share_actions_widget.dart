import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_button.dart';

/// Sends the member's squad link out of the app.
class SquadPromoShareActionsWidget extends StatelessWidget {
  const SquadPromoShareActionsWidget({required this.link, super.key});

  final String link;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomButton(
          text: 'squad_promo.share_invite'.tr(context: context),
          onTap: () async {
            try {
              // One text with the link inside: the share plugin refuses a
              // separate link next to a text.
              await SharePlus.instance.share(
                ShareParams(
                  text: 'squad_promo.share_text'.tr(
                    context: context,
                    args: [link],
                  ),
                ),
              );
            } catch (_) {
              if (!context.mounted) return;
              AppTopSnackBar.showError(
                context,
                'squad_promo.share_failed'.tr(context: context),
              );
            }
          },
        ),
        hSpace(8),
        CustomButton(
          text: 'teams.invite.copy_link'.tr(context: context),
          type: CustomButtonType.outline,
          onTap: () {
            Clipboard.setData(ClipboardData(text: link));
            AppTopSnackBar.showSuccess(
              context,
              'teams.invite.copied'.tr(context: context),
            );
          },
        ),
      ],
    );
  }
}
