import '../../data/models/public_deposit_policy_model.dart';
import '../../data/models/venue_availability_model.dart';
import '../../../booking/data/models/booking_quote_response_model.dart';
import '../../../booking/data/models/create_booking_response_model.dart';
import '../../../squad_promo/data/models/squad_promo_reward_model.dart';
import 'pitch_slot_filter.dart';

sealed class PitchBookingState {
  const PitchBookingState();
}

class PitchBookingInitial extends PitchBookingState {
  const PitchBookingInitial();
}

class PitchBookingLoading extends PitchBookingState {
  const PitchBookingLoading();
}

class PitchBookingLoaded extends PitchBookingState {
  const PitchBookingLoaded({
    required this.availability,
    required this.selectedPitchIndex,
    required this.selectedDayIndex,
    this.selectedSlot,
    this.quote,
    this.isQuoting = false,
    this.quoteError,
    this.isBooking = false,
    this.createdBooking,
    this.bookingError,
    this.isSlotsLoading = false,
    this.slotFilter = PitchSlotFilter.all,
    this.selectedSlotTaken = false,
    this.selectedDurationMinutes = 60,
    this.squadPromoReward,
    this.isSquadPromoUsed = false,
    this.policy,
    this.isPolicyLoading = false,
  });

  /// The venue's booking policy the player agrees to, once it is loaded.
  final PublicDepositPolicyModel? policy;
  final bool isPolicyLoading;

  /// The squad discount the player can use on this booking, if any.
  final SquadPromoRewardModel? squadPromoReward;

  /// Whether the price is asked for with [squadPromoReward].
  final bool isSquadPromoUsed;

  /// Someone else just held or booked [selectedSlot] (a live update): the
  /// player has to pick another time.
  final bool selectedSlotTaken;
  final int selectedDurationMinutes;

  final VenueAvailabilityModel availability;
  final int selectedPitchIndex;
  final int selectedDayIndex;
  final SlotModel? selectedSlot;
  final BookingQuoteResponseModel? quote;
  final bool isQuoting;
  final String? quoteError;
  final bool isBooking;
  final CreateBookingResponseModel? createdBooking;
  final String? bookingError;
  final bool isSlotsLoading;
  final PitchSlotFilter slotFilter;

  PitchSlotsModel? get currentPitch {
    if (availability.pitches.isEmpty) return null;
    if (selectedPitchIndex < availability.pitches.length) {
      return availability.pitches[selectedPitchIndex];
    }
    return availability.pitches.first;
  }

  bool canSelectDuration(int minutes) {
    final pitch = currentPitch;
    if (pitch == null) return false;
    if (selectedSlot case final slot?) {
      return pitch.canBookDurationFrom(slot, minutes);
    }
    return pitch.slots.any(
      (slot) => slot.isAvailable && pitch.canBookDurationFrom(slot, minutes),
    );
  }

  /// Every hourly tile covered by the selected booking is highlighted, so a
  /// two-hour selection is visible as two selected starts.
  bool isSlotWithinSelectedDuration(SlotModel slot) {
    final selected = selectedSlot;
    if (selected == null) return false;

    final selectedStart = DateTime.tryParse(selected.startUtc)?.toUtc();
    final selectedEnd = DateTime.tryParse(selected.endUtc)?.toUtc();
    final candidateStart = DateTime.tryParse(slot.startUtc)?.toUtc();
    if (selectedStart == null ||
        selectedEnd == null ||
        candidateStart == null) {
      return false;
    }

    return !candidateStart.isBefore(selectedStart) &&
        candidateStart.isBefore(selectedEnd);
  }

  /// The current pitch's slots that pass [slotFilter].
  List<SlotModel> get visibleSlots {
    final slots = currentPitch?.slots ?? const <SlotModel>[];
    return switch (slotFilter) {
      PitchSlotFilter.all => slots,
      PitchSlotFilter.selected => [
        for (final s in slots)
          if (isSlotWithinSelectedDuration(s)) s,
      ],
      PitchSlotFilter.available => [
        for (final s in slots)
          if (s.isAvailable) s,
      ],
      PitchSlotFilter.booked => [
        for (final s in slots)
          if (!s.isAvailable) s,
      ],
    };
  }

  PitchBookingLoaded copyWith({
    VenueAvailabilityModel? availability,
    int? selectedPitchIndex,
    int? selectedDayIndex,
    SlotModel? selectedSlot,
    bool clearSelectedSlot = false,
    BookingQuoteResponseModel? quote,
    bool clearQuote = false,
    bool? isQuoting,
    String? quoteError,
    bool clearQuoteError = false,
    bool? isBooking,
    CreateBookingResponseModel? createdBooking,
    bool clearCreatedBooking = false,
    String? bookingError,
    bool clearBookingError = false,
    bool? isSlotsLoading,
    PitchSlotFilter? slotFilter,
    bool? selectedSlotTaken,
    int? selectedDurationMinutes,
    SquadPromoRewardModel? squadPromoReward,
    bool clearSquadPromoReward = false,
    bool? isSquadPromoUsed,
    PublicDepositPolicyModel? policy,
    bool? isPolicyLoading,
  }) {
    return PitchBookingLoaded(
      availability: availability ?? this.availability,
      selectedPitchIndex: selectedPitchIndex ?? this.selectedPitchIndex,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      selectedSlot: clearSelectedSlot
          ? null
          : (selectedSlot ?? this.selectedSlot),
      quote: clearQuote ? null : (quote ?? this.quote),
      isQuoting: isQuoting ?? this.isQuoting,
      quoteError: clearQuoteError ? null : (quoteError ?? this.quoteError),
      isBooking: isBooking ?? this.isBooking,
      createdBooking: clearCreatedBooking
          ? null
          : (createdBooking ?? this.createdBooking),
      bookingError: clearBookingError
          ? null
          : (bookingError ?? this.bookingError),
      isSlotsLoading: isSlotsLoading ?? this.isSlotsLoading,
      slotFilter: slotFilter ?? this.slotFilter,
      selectedDurationMinutes:
          selectedDurationMinutes ?? this.selectedDurationMinutes,
      squadPromoReward: clearSquadPromoReward
          ? null
          : (squadPromoReward ?? this.squadPromoReward),
      isSquadPromoUsed:
          !clearSquadPromoReward && (isSquadPromoUsed ?? this.isSquadPromoUsed),
      policy: policy ?? this.policy,
      isPolicyLoading: isPolicyLoading ?? this.isPolicyLoading,
      // A different slot starts with no warning.
      selectedSlotTaken:
          selectedSlotTaken ??
          (clearSelectedSlot || selectedSlot != null
              ? false
              : this.selectedSlotTaken),
    );
  }
}

class PitchBookingError extends PitchBookingState {
  const PitchBookingError(this.message);
  final String message;
}
