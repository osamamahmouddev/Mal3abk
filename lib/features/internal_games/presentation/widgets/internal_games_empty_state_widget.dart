import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../cubit/internal_games_cubit.dart';
import '../../data/models/internal_games_route_model.dart';
import 'internal_games_create_action_button_widget.dart';
import 'internal_games_empty_pitch_illustration_widget.dart';

class InternalGamesEmptyStateWidget extends StatelessWidget {
  const InternalGamesEmptyStateWidget({required this.args, super.key});

  final InternalGamesRouteModel args;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () => context.read<InternalGamesCubit>().load(args.teamId),
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InternalGamesEmptyPitchIllustrationWidget(isDark: isDark),
                    hSpace(24),
                    Text(
                      'internal_games.empty_title'.tr(context: context),
                      style: AppTextStyles.font18Bold.copyWith(
                        color: colors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    hSpace(8),
                    Text(
                      'internal_games.empty_description'.tr(context: context),
                      style: AppTextStyles.font14Regular.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (args.canCreate) ...[
                      hSpace(24),
                      InternalGamesCreateActionButtonWidget(
                        teamId: args.teamId,
                        centered: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
