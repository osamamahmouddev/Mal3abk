import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../teams/data/models/team_summary_model.dart';
import '../cubit/squad_promo_cubit.dart';

class SquadPromoTeamPickerWidget extends StatefulWidget {
  const SquadPromoTeamPickerWidget({
    required this.teams,
    required this.selectedTeamId,
    super.key,
  });

  final List<TeamSummaryModel> teams;
  final String? selectedTeamId;

  @override
  State<SquadPromoTeamPickerWidget> createState() =>
      _SquadPromoTeamPickerWidgetState();
}

class _SquadPromoTeamPickerWidgetState
    extends State<SquadPromoTeamPickerWidget> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = _isFocused ? colorScheme.primary : colorScheme.outline;

    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'squad_promo.choose_team'.tr(context: context),
            style: AppTextStyles.font14Medium,
          ),
          hSpace(8),
          Listener(
            onPointerDown: (_) {
              if (!_isFocused) setState(() => _isFocused = true);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isDark
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: borderColor,
                  width: _isFocused ? 2.r : 1.25.r,
                ),
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withValues(
                            alpha: isDark ? .2 : .12,
                          ),
                          blurRadius: 10.r,
                          spreadRadius: 1.r,
                        ),
                      ]
                    : const [],
              ),
              child: DropdownButtonFormField<String>(
                initialValue: widget.selectedTeamId,
                onTap: () {
                  if (!_isFocused) setState(() => _isFocused = true);
                },
                isExpanded: true,
                borderRadius: BorderRadius.circular(12.r),
                dropdownColor: isDark
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.surface,
                iconEnabledColor: _isFocused
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsetsDirectional.symmetric(
                    horizontal: 12.w,
                    vertical: 11.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: widget.teams
                    .map(
                      (team) => DropdownMenuItem(
                        value: team.id,
                        child: Text(team.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (teamId) {
                  if (teamId != null) {
                    if (_isFocused) setState(() => _isFocused = false);
                    context.read<SquadPromoCubit>().selectTeam(teamId);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
