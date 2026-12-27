import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/animations/app_animations.dart';
import '../cubit/send_otp_cubit.dart';
import '../cubit/send_otp_state.dart';
import '../../../venue_auth/presentation/widgets/account_role_switch_widget.dart';

/// Hides the player/venue switch after the OTP request advances to code entry.
class LoginAccountRoleSwitchBlocBuilder extends StatelessWidget {
  const LoginAccountRoleSwitchBlocBuilder({
    required this.isOwner,
    required this.onChanged,
    super.key,
  });

  final bool isOwner;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SendOtpCubit, SendOtpState>(
      buildWhen: (previous, current) =>
          (previous is SendOtpSuccess) != (current is SendOtpSuccess),
      builder: (context, state) => AnimatedSwitcher(
        duration: AppAnimations.duration(context, AppAnimations.base),
        reverseDuration: AppAnimations.duration(context, AppAnimations.fast),
        switchInCurve: AppAnimations.standard,
        switchOutCurve: AppAnimations.emphasizedAccelerate,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        ),
        child: state is SendOtpSuccess
            ? const Offstage(key: ValueKey<String>('otp-role-switch-hidden'))
            : AccountRoleSwitchWidget(
                key: const ValueKey<String>('otp-role-switch-visible'),
                isOwner: isOwner,
                onChanged: onChanged,
              ),
      ),
    );
  }
}
