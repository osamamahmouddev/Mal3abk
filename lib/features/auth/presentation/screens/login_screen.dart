import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_back_button_widget.dart';
import '../../../../core/widgets/animated_brand_wordmark_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../squad_promo/presentation/widgets/squad_promo_login_note_widget.dart';
import '../../../venue_auth/presentation/widgets/owner_login_form_widget.dart';
import '../widgets/login_account_role_switch_bloc_builder.dart';
import '../widgets/login_step_bloc_builder.dart';
import '../widgets/send_otp_bloc_listener.dart';
import '../widgets/verify_otp_bloc_listener.dart';

class LoginScreen extends HookWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final phoneController = useTextEditingController();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final routeArguments = ModalRoute.of(context)?.settings.arguments;
    final isOwner = useState(
      routeArguments is LoginRouteArguments && routeArguments.isVenueLogin,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: AppColors.brandSurface,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Theme.of(context).scaffoldBackgroundColor,
          systemNavigationBarIconBrightness: isDarkMode
              ? Brightness.light
              : Brightness.dark,
        ),
        child: SafeArea(
          top: false,
          child: SendOtpBlocListener(
            child: VerifyOtpBlocListener(
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    height: 270.h,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.brandSurface,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(32.r),
                        ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      18.w,
                      MediaQuery.paddingOf(context).top + 12.h,
                      18.w,
                      24.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AppBackButtonWidget(),
                        ),
                        hSpace(12),
                        AnimatedBrandWordmarkWidget(
                          isDarkBackground: true,
                          height: 42.h,
                        ),
                        hSpace(8),
                        Text(
                          'onboarding.welcome.brand_tagline'.tr(
                            context: context,
                          ),
                          style: AppTextStyles.font20Bold.copyWith(
                            color: AppColors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        hSpace(6),
                        Text(
                          (isOwner.value
                                  ? 'venue_auth.login.title'
                                  : 'auth.login.title')
                              .tr(context: context),
                          style: AppTextStyles.font14Medium.copyWith(
                            color: AppColors.white,
                            height: 1.35,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        hSpace(32),
                        Transform.translate(
                          offset: Offset(0, -20.h),
                          child: CustomCardWidget(
                            padding: EdgeInsets.all(18.w),
                            borderRadius: 26,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                LoginAccountRoleSwitchBlocBuilder(
                                  isOwner: isOwner.value,
                                  onChanged: (value) => isOwner.value = value,
                                ),
                                hSpace(20),
                                if (isOwner.value)
                                  const OwnerLoginFormWidget()
                                else ...[
                                  const SquadPromoLoginNoteWidget(),
                                  LoginStepBlocBuilder(
                                    phoneController: phoneController,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
