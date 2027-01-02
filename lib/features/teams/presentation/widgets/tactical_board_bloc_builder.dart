import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_skeleton_widget.dart';
import '../cubit/tactical_board_cubit.dart';
import '../cubit/tactical_board_state.dart';
import 'tactical_bench_widget.dart';
import 'tactical_formation_selector_widget.dart';
import 'tactical_pitch_painter.dart';
import 'tactical_player_disc_widget.dart';

class TacticalBoardBlocBuilder extends StatefulWidget {
  const TacticalBoardBlocBuilder({
    required this.names,
    this.avatarUrls = const {},
    this.onPlayerTap,
    super.key,
  });

  /// Player id -> display name, from the team roster.
  final Map<String, String> names;
  final Map<String, String?> avatarUrls;
  final ValueChanged<String>? onPlayerTap;

  @override
  State<TacticalBoardBlocBuilder> createState() =>
      _TacticalBoardBlocBuilderState();
}

class _TacticalBoardBlocBuilderState extends State<TacticalBoardBlocBuilder>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ballController;
  bool? _reduceMotion;
  bool _motionStarted = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1380),
    );
    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 920),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = AppAnimations.isReduced(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    _entranceController.duration = AppAnimations.duration(
      context,
      const Duration(milliseconds: 1380),
    );
    _ballController.duration = AppAnimations.duration(
      context,
      const Duration(milliseconds: 920),
    );
    if (reduceMotion) {
      _entranceController
        ..stop()
        ..value = 1;
      _ballController
        ..stop()
        ..value = 0;
    } else if (_motionStarted) {
      _playMotion();
    }
  }

  @override
  void dispose() {
    _ballController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _startMotionWhenReady() {
    if (_motionStarted) return;
    _motionStarted = true;
    if (_reduceMotion == true) {
      _entranceController.value = 1;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _reduceMotion != true) _playMotion();
    });
  }

  void _playMotion() {
    if (_reduceMotion == true) return;
    _entranceController.forward(from: 0);
    _ballController.repeat();
  }

  double _slotEntranceProgress(int index) {
    if (_reduceMotion == true) return 1;
    final start = (0.025 + index * 0.075).clamp(0.0, 0.72);
    final end = (start + 0.25).clamp(0.0, 1.0);
    return Interval(
      start,
      end,
      curve: Curves.easeOutBack,
    ).transform(_entranceController.value);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TacticalBoardCubit, TacticalBoardState>(
      builder: (context, state) {
        if (state is! TacticalBoardSuccess) {
          return const CustomSkeletonWidget(height: 480, borderRadius: 18);
        }
        final board = state.board;
        final positions = board.formation.positions;
        _startMotionWhenReady();
        final cubit = context.read<TacticalBoardCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TacticalFormationSelectorWidget(board: board),
            hSpace(12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18.r),
              child: AspectRatio(
                aspectRatio: 0.68,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: TacticalPitchPainter(
                              isDark:
                                  Theme.of(context).brightness ==
                                  Brightness.dark,
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _entranceController,
                          builder: (context, child) => Stack(
                            children: [
                              for (final (slot, position) in positions.indexed)
                                AnimatedPositioned(
                                  key: ValueKey('slot-$slot'),
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                  left: position.dx * w - 36.w,
                                  // The goalkeeper's name stays above the goal line.
                                  top: math.min(
                                    (1 - position.dy) * h - 28.r,
                                    h - context.textHeight(78),
                                  ),
                                  child: TacticalPlayerDiscWidget(
                                    slot: slot,
                                    avatarUrl: switch (board.slots[slot]) {
                                      final id? => widget.avatarUrls[id],
                                      null => null,
                                    },
                                    label: switch (board.slots[slot]) {
                                      final id? =>
                                        (widget.names[id] ?? '؟').initials,
                                      null => '+',
                                    },
                                    name: switch (board.slots[slot]) {
                                      final id? => widget.names[id] ?? '',
                                      null => 'teams.tactics.empty'.tr(
                                        context: context,
                                      ),
                                    },
                                    entranceProgress: _slotEntranceProgress(
                                      slot,
                                    ),
                                    isSelected: state.selectedSlot == slot,
                                    isGoalkeeper: slot == 0,
                                    isEmptySlot: board.slots[slot] == null,
                                    onTap: () {
                                      final playerId = board.slots[slot];
                                      if (state.selectedSlot != null) {
                                        cubit.tapSlot(slot);
                                      } else if (playerId != null &&
                                          widget.onPlayerTap != null) {
                                        cubit.selectSlot(slot);
                                        widget.onPlayerTap!(playerId);
                                      } else {
                                        cubit.tapSlot(slot);
                                      }
                                    },
                                    onSwap: cubit.swap,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 34.h,
                          left: (w - 40.r) / 2,
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: AnimatedBuilder(
                                animation: _ballController,
                                builder: (context, child) {
                                  final bounce = math.sin(
                                    math.pi * _ballController.value,
                                  );
                                  final grounded = 1 - bounce;
                                  return Transform.translate(
                                    offset: Offset(0, -20.h * bounce),
                                    child: Transform.scale(
                                      scaleX: 1 + (0.1 * grounded),
                                      scaleY: 1 - (0.1 * grounded),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Lottie.asset(
                                  AppAssets.homeSoccerBallLottie,
                                  width: 40.r,
                                  height: 40.r,
                                  fit: BoxFit.contain,
                                  animate: _reduceMotion != true,
                                  repeat: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            hSpace(8),
            Text(
              'teams.tactics.hint'.tr(context: context),
              style: AppTextStyles.font12Regular,
              textAlign: TextAlign.center,
            ),
            hSpace(14),
            TacticalBenchWidget(board: board, names: widget.names),
          ],
        );
      },
    );
  }
}
