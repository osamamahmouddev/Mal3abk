import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_top_snack_bar.dart';
import '../cubit/owner_register_cubit.dart';
import '../cubit/owner_register_state.dart';

class OwnerRegisterBlocListener extends StatelessWidget {
  const OwnerRegisterBlocListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OwnerRegisterCubit, OwnerRegisterState>(
      listenWhen: (previous, current) =>
          current is OwnerRegisterSuccess &&
          (previous is! OwnerRegisterSuccess ||
              (!previous.resent && current.resent)),
      listener: (context, state) {
        if (state is! OwnerRegisterSuccess) return;
        final message = state.resent
            ? 'venue_auth.register.resent'.tr(context: context)
            : 'venue_auth.register.sent_notice'.tr(
                context: context,
                args: [state.phoneNumber],
              );
        AppTopSnackBar.showSuccess(context, message);
      },
      child: child,
    );
  }
}
