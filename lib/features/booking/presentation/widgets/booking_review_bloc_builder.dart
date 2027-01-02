import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/login_required_bottom_sheet.dart';
import '../../../explore/presentation/widgets/slot_taken_listener_widget.dart';
import '../../../explore/presentation/cubit/pitch_booking_cubit.dart';
import '../../../explore/presentation/cubit/pitch_booking_state.dart';
import 'booking_review_error_widget.dart';
import 'booking_review_loaded_widget.dart';
import 'booking_review_loading_widget.dart';

class BookingReviewBlocBuilder extends StatelessWidget {
  const BookingReviewBlocBuilder({
    required this.agreedToPolicy,
    required this.onAgreedChanged,
    this.bookingForTeam = false,
    this.onBookingForTeamChanged,
    this.showTeamOption = false,
    this.teamBookingEnabled = true,
    super.key,
  });

  /// A guest who browsed without signing in gets this when booking.
  static const String unauthorizedKey = 'errors.unauthorized';

  final bool agreedToPolicy;
  final ValueChanged<bool> onAgreedChanged;
  final bool bookingForTeam;
  final ValueChanged<bool>? onBookingForTeamChanged;
  final bool showTeamOption;
  final bool teamBookingEnabled;

  @override
  Widget build(BuildContext context) {
    // Someone else took the slot: keep the review visible so the player sees
    // why submission is blocked and can go back deliberately.
    return SlotTakenListenerWidget(
      child: BlocConsumer<PitchBookingCubit, PitchBookingState>(
        // Once per answer: a live slot update or the policy arriving must not
        // open the booking's page or show the same error again.
        listenWhen: (previous, current) =>
            current is! PitchBookingLoaded ||
            previous is! PitchBookingLoaded ||
            (current.createdBooking != null &&
                previous.createdBooking == null) ||
            (current.bookingError != null &&
                current.bookingError != previous.bookingError),
        listener: (context, state) async {
          switch (state) {
            case PitchBookingLoaded(
              :final bookingError,
              :final createdBooking,
              :final currentPitch,
            ):
              if (bookingError == unauthorizedKey) {
                final signedIn = await LoginRequiredBottomSheet.requestSignIn(
                  context,
                  descriptionKey: 'auth.login_required.booking_description',
                );
                if (!signedIn || !context.mounted) return;
                final cubit = context.read<PitchBookingCubit>();
                // A squad discount changes the price: the player sees it
                // before booking.
                if (await cubit.prepareReview()) return;
                await cubit.createBookingHold(bookForTeam: bookingForTeam);
              } else if (bookingError case final error?) {
                HapticFeedback.heavyImpact();
                AppTopSnackBar.showError(context, error.tr(context: context));
              } else if (createdBooking case final booking?) {
                HapticFeedback.mediumImpact();
                final bookingWithPitch = booking.copyWith(
                  pitchName: currentPitch?.name,
                );
                final cubit = context.read<PitchBookingCubit>();
                await Navigator.of(context).pushReplacementNamed(
                  AppRoutes.depositInstructions,
                  arguments: bookingWithPitch,
                );
                await cubit.startNextBooking();
              }
            case PitchBookingInitial() || PitchBookingLoading():
            case PitchBookingError():
              return;
          }
        },
        builder: (context, state) => switch (state) {
          final PitchBookingLoaded loaded => BookingReviewLoadedWidget(
            state: loaded,
            agreedToPolicy: agreedToPolicy,
            onAgreedChanged: onAgreedChanged,
            bookingForTeam: bookingForTeam,
            onBookingForTeamChanged: onBookingForTeamChanged,
            showTeamOption: showTeamOption,
            teamBookingEnabled: teamBookingEnabled,
          ),
          PitchBookingError(:final message) => BookingReviewErrorWidget(
            message: message,
          ),
          PitchBookingInitial() ||
          PitchBookingLoading() => const BookingReviewLoadingWidget(),
        },
      ),
    );
  }
}
