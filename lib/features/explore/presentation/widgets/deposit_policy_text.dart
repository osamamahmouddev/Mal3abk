import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/extensions/app_display_extensions.dart';
import '../../data/models/public_deposit_policy_model.dart';

/// How a venue's booking policy reads to a player.
extension DepositPolicyText on PublicDepositPolicyModel {
  /// What comes back when the player cancels in time.
  String refundText(BuildContext context) => switch (refundEligibility) {
    'NoRefund' => _text(context, 'no_refund'),
    'PartialRefund' => _text(context, 'partial_refund', [
      refundPercentage,
      cancellationDeadlineHours,
    ]),
    _ => _text(context, 'full_refund', [cancellationDeadlineHours]),
  };

  String noShowText(BuildContext context) => switch (noShowRule) {
    'ForfeitFullAmount' => _text(context, 'no_show_full'),
    'NoPenalty' => _text(context, 'no_show_none'),
    _ => _text(context, 'no_show_deposit'),
  };

  String lateArrivalText(BuildContext context) =>
      _text(context, 'late_grace', [lateArrivalGraceMinutes]);

  String _text(BuildContext context, String key, [List<num>? values]) =>
      'explore.venue.policy.$key'.tr(
        context: context,
        args: [
          for (final value in values ?? const <num>[])
            value.round().toLocalizedDigits(context.locale.languageCode),
        ],
      );
}
