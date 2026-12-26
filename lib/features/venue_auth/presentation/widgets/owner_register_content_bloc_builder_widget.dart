import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_back_button_widget.dart';
import '../../../../core/widgets/brand_wordmark_widget.dart';
import '../cubit/owner_register_cubit.dart';
import '../cubit/owner_register_state.dart';
import 'owner_register_done_widget.dart';
import 'owner_register_form_widget.dart';

class OwnerRegisterContentBlocBuilderWidget extends StatelessWidget {
  const OwnerRegisterContentBlocBuilderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerRegisterCubit, OwnerRegisterState>(
      buildWhen: (previous, current) =>
          (previous is OwnerRegisterSuccess) !=
          (current is OwnerRegisterSuccess),
      builder: (context, state) {
        final done = state is OwnerRegisterSuccess;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppBackButtonWidget(),
            ),
            hSpace(12),
            BrandWordmarkWidget(height: 38.h),
            hSpace(22),
            Text(
              (done
                      ? 'venue_auth.register.done_title'
                      : 'venue_auth.register.title')
                  .tr(context: context),
              style: AppTextStyles.font24Bold,
              textAlign: TextAlign.center,
            ),
            hSpace(8),
            if (done)
              const OwnerRegisterDoneWidget()
            else ...[
              Text(
                'venue_auth.register.subtitle'.tr(context: context),
                style: AppTextStyles.font14Regular,
                textAlign: TextAlign.center,
              ),
              hSpace(22),
              const OwnerRegisterFormWidget(),
            ],
          ],
        );
      },
    );
  }
}
