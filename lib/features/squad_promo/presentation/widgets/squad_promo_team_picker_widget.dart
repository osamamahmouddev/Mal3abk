import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../teams/data/models/team_summary_model.dart';
import '../cubit/squad_promo_cubit.dart';

class SquadPromoTeamPickerWidget extends StatelessWidget {
  const SquadPromoTeamPickerWidget({
    required this.teams,
    required this.selectedTeamId,
    super.key,
  });

  final List<TeamSummaryModel> teams;
  final String? selectedTeamId;

  @override
  Widget build(BuildContext context) {
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'squad_promo.choose_team'.tr(context: context),
            style: AppTextStyles.font14Medium,
          ),
          hSpace(8),
          DropdownButtonFormField<String>(
            initialValue: selectedTeamId,
            isExpanded: true,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            items: teams
                .map(
                  (team) => DropdownMenuItem(
                    value: team.id,
                    child: Text(team.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (teamId) {
              if (teamId != null) {
                context.read<SquadPromoCubit>().selectTeam(teamId);
              }
            },
          ),
        ],
      ),
    );
  }
}
