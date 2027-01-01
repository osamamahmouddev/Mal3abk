import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_text_form_field.dart';
import '../../domain/use_cases/join_team_by_code_use_case.dart';

/// The team code to type, or already filled in from a link.
class JoinTeamCodeFieldWidget extends StatelessWidget {
  const JoinTeamCodeFieldWidget({
    required this.controller,
    required this.autofocus,
    super.key,
  });

  final TextEditingController controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'teams.join.code_label'.tr(context: context),
          style: AppTextStyles.font15Bold,
        ),
        hSpace(10),
        Text(
          'teams.join.code_desc'.tr(context: context),
          style: AppTextStyles.font13Regular,
        ),
        hSpace(14),
        CustomTextFormField(
          controller: controller,
          hintText: 'ABC234',
          autofocus: autofocus,
          textAlign: TextAlign.center,
          borderColor: AppColors.successGreen,
          focusedBorderColor: AppColors.successGreen,
          style: AppTextStyles.font22Bold,
          hintStyle: AppTextStyles.font22Bold.copyWith(
            color: AppColors.textDisabled,
          ),
          inputFormatters: [
            LengthLimitingTextInputFormatter(JoinTeamByCodeUseCase.codeLength),
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
          ],
        ),
      ],
    );
  }
}
