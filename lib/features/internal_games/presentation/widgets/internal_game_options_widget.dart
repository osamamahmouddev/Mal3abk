import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';

class InternalGameOptionsWidget extends StatelessWidget {
  const InternalGameOptionsWidget({
    required this.size,
    required this.duration,
    required this.onSize,
    required this.onDuration,
    super.key,
  });
  final int size;
  final int duration;
  final ValueChanged<int> onSize;
  final ValueChanged<int> onDuration;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'internal_games.players_per_side'.tr(context: context),
        style: AppTextStyles.font14SemiBold,
      ),
      hSpace(8),
      Wrap(
        spacing: 8.w,
        children: [
          for (final n in [5, 7, 11])
            ChoiceChip(
              label: Text(
                NumberFormat.decimalPattern(
                  context.locale.languageCode,
                ).format(n),
              ),
              selected: size == n,
              onSelected: (_) => onSize(n),
            ),
        ],
      ),
      hSpace(12),
      Text(
        'internal_games.duration'.tr(context: context),
        style: AppTextStyles.font14SemiBold,
      ),
      hSpace(8),
      DropdownButton<int>(
        value: duration,
        isExpanded: true,
        items: [
          for (final n in {30, 60, 90, 120, 180, 240, duration})
            DropdownMenuItem(
              value: n,
              child: Text(
                NumberFormat.decimalPattern(
                  context.locale.languageCode,
                ).format(n),
              ),
            ),
        ],
        onChanged: (n) {
          if (n != null) onDuration(n);
        },
      ),
    ],
  );
}
