import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/internal_game_form_route_model.dart';
import '../cubit/internal_game_form_cubit.dart';
import 'internal_game_form_bloc_listener.dart';
import 'internal_game_form_widget.dart';

class InternalGameCreateDialogWidget extends StatelessWidget {
  const InternalGameCreateDialogWidget({required this.teamId, super.key});

  final String teamId;

  static Future<void> show(BuildContext context, {required String teamId}) =>
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'internal_games.create'.tr(context: context),
        barrierColor: AppColors.brandSurface.withValues(alpha: 0.55),
        transitionDuration: AppAnimations.duration(context, AppAnimations.slow),
        pageBuilder: (context, animation, secondaryAnimation) =>
            BlocProvider<InternalGameFormCubit>(
              create: (_) => sl<InternalGameFormCubit>(),
              child: InternalGameFormBlocListener(
                child: InternalGameCreateDialogWidget(teamId: teamId),
              ),
            ),
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: AppAnimations.emphasizedDecelerate,
            reverseCurve: AppAnimations.emphasizedAccelerate,
          );
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(curve),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1).animate(curve),
                child: child,
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520.w, maxHeight: maxHeight),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(18.w, 12.h, 10.w, 4.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'internal_games.create'.tr(context: context),
                      style: AppTextStyles.font18Bold.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'common.close'.tr(context: context),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: AppColors.borderInput.withValues(alpha: 0.6),
            ),
            Expanded(
              child: InternalGameFormWidget(
                args: InternalGameFormRouteModel(teamId: teamId),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
