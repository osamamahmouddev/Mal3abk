import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_chip_widget.dart';
import '../../../../core/widgets/soccer_ball_icon_widget.dart';
import '../../data/models/formation_model.dart';
import '../../data/models/tactics_board_model.dart';
import '../cubit/tactical_board_cubit.dart';

class TacticalFormationSelectorWidget extends StatelessWidget {
  const TacticalFormationSelectorWidget({required this.board, super.key});

  final TacticsBoardModel board;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final cubit = context.read<TacticalBoardCubit>();
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SelectorHeading(
                icon: Icon(
                  Icons.groups_2_outlined,
                  size: 18.r,
                  color: colorScheme.onSurface,
                ),
                title: 'teams.tactics.size_section'.tr(context: context),
              ),
              hSpace(8),
              Wrap(
                spacing: 8.w,
                runSpacing: 7.h,
                children: [
                  for (final size in const [5, 7, 11])
                    CustomChipWidget(
                      // Both sides have the same number: "٥ ضد ٥".
                      label: 'teams.tactics.size'.tr(
                        context: context,
                        args: [
                          size.toLocalizedDigits(lang),
                          size.toLocalizedDigits(lang),
                        ],
                      ),
                      isSelected: board.playersPerSide == size,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        cubit.changeSize(size);
                      },
                    ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: Divider(height: 1, color: colorScheme.outlineVariant),
              ),
              _SelectorHeading(
                icon: SoccerBallIconWidget(size: 18.r),
                title: 'teams.tactics.formation_section'.tr(context: context),
              ),
              hSpace(8),
              Wrap(
                spacing: 8.w,
                runSpacing: 7.h,
                children: [
                  for (final formation in FormationModel.forSize(
                    board.playersPerSide,
                  ))
                    CustomChipWidget(
                      label: formation.name,
                      isSelected: board.formationName == formation.name,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        cubit.changeFormation(formation);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectorHeading extends StatelessWidget {
  const _SelectorHeading({required this.icon, required this.title});

  final Widget icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      icon,
      vSpace(7),
      Text(title, style: AppTextStyles.font13Bold),
    ],
  );
}
