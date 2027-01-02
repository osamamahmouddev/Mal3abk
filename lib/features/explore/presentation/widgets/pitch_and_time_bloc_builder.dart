import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/login_required_bottom_sheet.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../cubit/pitch_booking_cubit.dart';
import '../cubit/pitch_booking_state.dart';
import 'pitch_and_time_loaded_widget.dart';
import 'pitch_and_time_skeleton_widget.dart';
import 'slot_taken_listener_widget.dart';

class PitchAndTimeBlocBuilder extends StatelessWidget {
  const PitchAndTimeBlocBuilder({
    required this.venueId,
    required this.venueName,
    required this.pitchIndex,
    this.initialPitchId,
    required this.initialDayIndex,
    this.initialStartUtc,
    this.matchId,
    this.teamId,
    super.key,
  });

  final String venueId;
  final String venueName;
  final int pitchIndex;
  final String? initialPitchId;
  final int initialDayIndex;
  final DateTime? initialStartUtc;
  final String? matchId;
  final String? teamId;

  @override
  Widget build(BuildContext context) {
    final title = 'explore.slots.title'.tr(context: context);
    return BlocConsumer<PitchBookingCubit, PitchBookingState>(
      // Once per refused price: other changes keep the same error, and each
      // would open one more sheet over the first.
      listenWhen: (previous, current) =>
          _needsSignIn(current) && !_needsSignIn(previous),
      listener: (context, _) => _promptAndRefreshQuote(context),
      builder: (context, state) => switch (state) {
        PitchBookingLoaded() => SlotTakenListenerWidget(
          child: PitchAndTimeLoadedWidget(state: state, venueName: venueName),
        ),
        PitchBookingError(:final message) => Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: CustomAppBarWidget(title: title, subtitle: venueName),
          body: CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () =>
                context.read<PitchBookingCubit>().loadAvailability(
                  venueId,
                  dayIndex: initialDayIndex,
                  pitchIndex: pitchIndex,
                  initialPitchId: initialPitchId,
                  initialStartUtc: initialStartUtc,
                  matchId: matchId,
                  teamId: teamId,
                ),
          ),
        ),
        _ => Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: CustomAppBarWidget(title: title, subtitle: venueName),
          body: const PitchAndTimeSkeletonWidget(),
        ),
      },
    );
  }

  static bool _needsSignIn(PitchBookingState state) =>
      state is PitchBookingLoaded && state.quoteError == 'errors.unauthorized';

  Future<void> _promptAndRefreshQuote(BuildContext context) async {
    final cubit = context.read<PitchBookingCubit>();
    final signedIn = await LoginRequiredBottomSheet.requestSignIn(
      context,
      descriptionKey: 'auth.login_required.booking_description',
    );
    if (!signedIn || !context.mounted) return;
    final current = cubit.state;
    if (current is! PitchBookingLoaded) return;
    final slot = current.selectedSlot;
    if (slot != null) await cubit.fetchQuoteForSlot(slot);
  }
}
