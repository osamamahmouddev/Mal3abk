import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../widgets/owner_register_bloc_listener.dart';
import '../widgets/owner_register_content_bloc_builder_widget.dart';

/// A venue owner creates an account from the app, the same request the venue
/// web sign-up sends; the activation link then arrives by text message.
class OwnerRegisterScreen extends StatelessWidget {
  const OwnerRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
          child: const OwnerRegisterBlocListener(
            child: OwnerRegisterContentBlocBuilderWidget(),
          ),
        ),
      ),
    );
  }
}
