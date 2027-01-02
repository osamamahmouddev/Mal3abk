import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/core/services/realtime_service.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/booking/data/models/booking_status.dart';
import 'package:mal3abk/features/booking/data/models/booking_quote_request_body.dart';
import 'package:mal3abk/features/booking/data/models/booking_quote_response_model.dart';
import 'package:mal3abk/features/booking/data/models/create_booking_request_body.dart';
import 'package:mal3abk/features/booking/data/models/create_booking_response_model.dart';
import 'package:mal3abk/features/booking/domain/use_cases/create_booking_use_case.dart';
import 'package:mal3abk/features/booking/domain/use_cases/get_booking_detail_use_case.dart';
import 'package:mal3abk/features/booking/domain/use_cases/get_booking_quote_use_case.dart';
import 'package:mal3abk/features/booking/presentation/cubit/booking_details_cubit.dart';
import 'package:mal3abk/features/explore/data/models/venue_availability_model.dart';
import 'package:mal3abk/features/explore/domain/use_cases/get_venue_availability_use_case.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_cubit.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_state.dart';
import 'package:mal3abk/features/squad_promo/data/models/squad_promo_status_model.dart';
import 'package:mal3abk/features/squad_promo/data/models/squad_promo_reward_model.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/find_squad_promo_reward_use_case.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/get_squad_promo_status_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockAvailability extends Mock implements GetVenueAvailabilityUseCase {}

class _MockQuote extends Mock implements GetBookingQuoteUseCase {}

class _MockCreate extends Mock implements CreateBookingUseCase {}

class _MockDetail extends Mock implements GetBookingDetailUseCase {}

class _MockFindReward extends Mock implements FindSquadPromoRewardUseCase {}

class _MockSquadPromoStatus extends Mock
    implements GetSquadPromoStatusUseCase {}

/// Live updates pushed by hand, and the venue days asked for recorded.
class _FakeRealtime implements RealtimeService {
  final slots = StreamController<SlotStatusUpdate>.broadcast();
  final bookings = StreamController<BookingStatusUpdate>.broadcast();
  final reconnects = StreamController<void>.broadcast();
  final watched = <String>[];
  final left = <String>[];

  @override
  Stream<SlotStatusUpdate> get slotUpdates => slots.stream;
  @override
  Stream<BookingStatusUpdate> get bookingUpdates => bookings.stream;
  @override
  Stream<void> get reconnected => reconnects.stream;
  @override
  Future<void> watchVenue(String venueId, String date) async =>
      watched.add('$venueId|$date');
  @override
  Future<void> leaveVenue(String venueId, String date) async =>
      left.add('$venueId|$date');
  @override
  Future<void> connect() async {}
  @override
  Future<void> disconnect() async {}
  @override
  Stream<ChatMessageUpdate> get chatMessageUpdates => const Stream.empty();
  @override
  Stream<ChatMessageDeletedUpdate> get chatMessageDeletedUpdates =>
      const Stream.empty();
  @override
  Stream<ChatUserBannedUpdate> get chatUserBannedUpdates =>
      const Stream.empty();
  @override
  Stream<ChatReactionUpdate> get chatReactionUpdates => const Stream.empty();
  @override
  Stream<ChatTypingUpdate> get chatTypingUpdates => const Stream.empty();
  @override
  Stream<ChatPresenceUpdate> get chatPresenceUpdates => const Stream.empty();
  @override
  Stream<ChatRoomReadUpdate> get chatRoomReadUpdates => const Stream.empty();
  @override
  Future<void> joinGlobalChat() async {}
  @override
  Future<void> joinTeamChat(String teamId) async {}
  @override
  Future<void> leaveTeamChat(String roomId) async {}
  @override
  Future<void> sendGlobalTyping(bool isTyping) async {}
  @override
  Future<void> sendTeamTyping(String teamId, bool isTyping) async {}
}

const _venue = 'venue-1';
const _pitch = 'pitch-1';
const _nine = '2026-11-20T07:00:00Z';
const _ten = '2026-11-20T08:00:00Z';

SlotModel _slot(String start, int state) => SlotModel(
  startUtc: start,
  endUtc: start.replaceFirst(RegExp(r'T\d\d'), 'T${_hourAfter(start)}'),
  startLocal: '',
  endLocal: '',
  state: state,
  price: 400,
);

String _hourAfter(String start) =>
    (int.parse(start.substring(11, 13)) + 1).toString().padLeft(2, '0');

VenueAvailabilityModel _day({int nine = 0, int ten = 0}) =>
    VenueAvailabilityModel(
      venueId: _venue,
      businessDate: '2026-11-20',
      currency: 'EGP',
      generatedAtUtc: '2026-11-19T10:00:00Z',
      pitches: [
        PitchSlotsModel(
          pitchId: _pitch,
          name: 'Main',
          slotMinutes: 60,
          incrementMinutes: 60,
          slots: [_slot(_nine, nine), _slot(_ten, ten)],
        ),
      ],
    );

SlotStatusUpdate _update(String start, String status, {int second = 1}) =>
    SlotStatusUpdate(
      venueId: _venue,
      pitchId: _pitch,
      startUtc: DateTime.parse(start),
      endUtc: DateTime.parse(start).add(const Duration(hours: 1)),
      status: status,
      changedAtUtc: DateTime.utc(2026, 11, 19, 12, 0, second),
    );

const _quote = BookingQuoteResponseModel(
  quoteToken: 'q',
  expiresAtUtc: '2026-11-19T12:15:00Z',
  currency: 'EGP',
  subtotal: 400,
  discount: 0,
  fees: 0,
  total: 400,
  deposit: 120,
  remainingBalance: 280,
  subjectToConfirmation: true,
  confirmationNote: '',
);

const _booking = CreateBookingResponseModel(
  bookingId: 'b1',
  bookingReference: 'MLB-1',
  venueId: _venue,
  pitchId: _pitch,
  startUtc: _nine,
  endUtc: _ten,
  status: BookingStatus.pendingDeposit,
  holdExpiresAtUtc: '2026-11-19T12:30:00Z',
  totalPrice: 400,
  depositAmount: 120,
  currency: 'EGP',
);

const _taken = AppApiFailure(
  message: 'errors.booking.slot_taken',
  code: 'Booking.SlotOverlap',
  statusCode: 409,
);

void main() {
  late _MockAvailability availability;
  late _MockQuote quote;
  late _MockCreate create;
  late _FakeRealtime realtime;
  late _MockSquadPromoStatus squadPromoStatus;
  late _MockFindReward findReward;
  late PitchBookingCubit cubit;

  setUpAll(() {
    CairoTime.initialize();
    registerFallbackValue(
      const BookingQuoteRequestBody(pitchId: '', startUtc: '', endUtc: ''),
    );
    registerFallbackValue(
      const CreateBookingRequestBody(
        pitchId: '',
        startUtc: '',
        endUtc: '',
        quoteToken: '',
        expectedPrice: 0,
      ),
    );
  });

  setUp(() {
    availability = _MockAvailability();
    quote = _MockQuote();
    create = _MockCreate();
    squadPromoStatus = _MockSquadPromoStatus();
    findReward = _MockFindReward();
    when(() => findReward()).thenAnswer((_) async => null);
    realtime = _FakeRealtime();
    when(
      () => availability(any(), any()),
    ).thenAnswer((_) async => ApiResult.success(_day()));
    // The price is not what these tests are about.
    when(() => quote(any())).thenAnswer(
      (_) async => const ApiResult.failure(AppApiFailure(message: 'x')),
    );
    cubit = PitchBookingCubit(
      getVenueAvailabilityUseCase: availability,
      getBookingQuoteUseCase: quote,
      createBookingUseCase: create,
      getSquadPromoStatusUseCase: squadPromoStatus,
      findSquadPromoRewardUseCase: findReward,
      realtime: realtime,
    );
  });

  tearDown(() => cubit.close());

  PitchBookingLoaded loaded() => cubit.state as PitchBookingLoaded;

  int stateOf(String start) =>
      loaded().currentPitch!.slots.firstWhere((s) => s.startUtc == start).state;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('PitchBookingCubit squad discount on an ordinary booking', () {
    const reward = SquadPromoRewardModel(
      teamId: 'team-1',
      teamName: 'Lions',
      discountPercent: 15,
    );

    List<String?> askedFor() => verify(() => quote(captureAny())).captured
        .map((b) => (b as BookingQuoteRequestBody).squadPromoTeamId)
        .toList();

    setUp(() {
      when(
        () => quote(any()),
      ).thenAnswer((_) async => const ApiResult.success(_quote));
    });

    test('is used by default and can be kept for later', () async {
      when(() => findReward()).thenAnswer((_) async => reward);
      await cubit.loadAvailability(_venue);

      expect(await cubit.prepareReview(), isTrue);
      expect(loaded().squadPromoReward, reward);
      expect(loaded().isSquadPromoUsed, isTrue);

      await cubit.setSquadPromoUsed(false);
      expect(loaded().isSquadPromoUsed, isFalse);
      expect(loaded().squadPromoReward, reward, reason: 'still offered');

      expect(askedFor(), [null, 'team-1', null]);
      expect(loaded().isQuoting, isFalse);
    });

    test('the next booking forgets the last one and its discount', () async {
      when(() => findReward()).thenAnswer((_) async => reward);
      await cubit.loadAvailability(_venue);
      await cubit.prepareReview();
      cubit.emit(loaded().copyWith(createdBooking: _booking));
      // The booking used the squad's only discount.
      when(() => findReward()).thenAnswer((_) async => null);

      await cubit.startNextBooking();

      expect(loaded().createdBooking, isNull);
      expect(loaded().quote, isNull);
      expect(loaded().selectedSlot, isNull);
      expect(loaded().squadPromoReward, isNull);
      expect(loaded().isSquadPromoUsed, isFalse);
      verify(() => availability(_venue, any())).called(2);

      await cubit.selectSlot(loaded().currentPitch!.slots.first);
      expect(await cubit.prepareReview(), isFalse);
      expect(askedFor().last, isNull, reason: 'no discount is asked for');
      expect(loaded().quote, _quote);
    });

    test('without one the price already shown is kept', () async {
      await cubit.loadAvailability(_venue);

      expect(await cubit.prepareReview(), isFalse);

      expect(askedFor(), [null]);
      expect(loaded().quote, _quote);
      expect(loaded().isQuoting, isFalse);
    });

    test('a match booking keeps asking for its own team only', () async {
      when(() => squadPromoStatus('team-9')).thenAnswer(
        (_) async => const ApiResult.failure(AppApiFailure(message: 'x')),
      );
      await cubit.loadAvailability(_venue, matchId: 'm', teamId: 'team-9');

      expect(await cubit.prepareReview(), isFalse);

      verifyNever(() => findReward());
    });

    test('falls back to the normal price when it is gone', () async {
      when(() => findReward()).thenAnswer((_) async => reward);
      when(() => quote(any())).thenAnswer((call) async {
        final body = call.positionalArguments.first as BookingQuoteRequestBody;
        return body.squadPromoTeamId == null
            ? const ApiResult.success(_quote)
            : const ApiResult.failure(
                AppApiFailure(
                  message: 'errors.booking.squad_promo_gone',
                  code: 'Quote.SquadPromoUnavailable',
                ),
              );
      });
      await cubit.loadAvailability(_venue);

      await cubit.prepareReview();
      await settle();

      expect(loaded().quote, _quote);
      expect(loaded().quoteError, isNull);
      expect(loaded().squadPromoReward, isNull);
      expect(askedFor(), [null, 'team-1', null]);
    });

    test(
      'a teammate using it first is said once, with the new price',
      () async {
        when(() => findReward()).thenAnswer((_) async => reward);
        when(
          () => create(
            body: any(named: 'body'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        ).thenAnswer(
          (_) async => const ApiResult.failure(
            AppApiFailure(
              message: 'errors.booking.squad_promo_gone',
              code: 'Booking.SquadPromoAlreadyRedeemed',
            ),
          ),
        );
        await cubit.loadAvailability(_venue);
        await cubit.prepareReview();
        final errors = <String>[];
        final listening = cubit.stream.listen((s) {
          if (s is PitchBookingLoaded && s.bookingError != null) {
            errors.add(s.bookingError!);
          }
        });

        expect(await cubit.createBookingHold(), isFalse);
        await settle();
        await listening.cancel();

        expect(errors, ['errors.booking.squad_promo_gone']);
        expect(loaded().squadPromoReward, isNull);
        expect(loaded().quote, _quote);
        expect(askedFor().last, isNull);
      },
    );
  });

  group('PitchBookingCubit quotes', () {
    test(
      'requests a team discount only when the server reports it redeemable',
      () async {
        const promoStatus = SquadPromoStatusModel(
          status: 'available',
          reasonCode: 'reward_ready',
          featureEnabled: true,
          isQualified: true,
          canRedeem: true,
          activeTeamMembers: 5,
          requiredTeamMembers: 5,
          attributedActiveMembers: 4,
          requiredAttributedMembers: 4,
          discountPercent: 15,
        );
        when(
          () => squadPromoStatus('team-1'),
        ).thenAnswer((_) async => const ApiResult.success(promoStatus));
        when(() => quote(any())).thenAnswer(
          (_) async => const ApiResult.success(
            BookingQuoteResponseModel(
              quoteToken: 'team-quote',
              expiresAtUtc: '2026-11-19T12:15:00Z',
              currency: 'EGP',
              subtotal: 400,
              discount: 60,
              fees: 0,
              total: 340,
              deposit: 102,
              remainingBalance: 238,
              subjectToConfirmation: true,
              confirmationNote: '',
              squadPromoDiscount: 60,
              squadPromoTeamId: 'team-1',
            ),
          ),
        );

        await cubit.loadAvailability(
          _venue,
          matchId: 'match-1',
          teamId: 'team-1',
        );

        final quoteRequest =
            verify(() => quote(captureAny())).captured.single
                as BookingQuoteRequestBody;
        expect(quoteRequest.squadPromoTeamId, 'team-1');
        final loaded = cubit.state as PitchBookingLoaded;
        expect(loaded.quote?.squadPromoDiscount, 60);
        expect(loaded.quote?.squadPromoTeamId, 'team-1');
        verify(() => squadPromoStatus('team-1')).called(1);
      },
    );

    test(
      'changing to two hours quotes the full interval and clears the old price',
      () async {
        when(
          () => quote(any()),
        ).thenAnswer((_) async => const ApiResult.success(_quote));
        await cubit.loadAvailability(_venue);
        final pending = Completer<ApiResult<BookingQuoteResponseModel>>();
        when(() => quote(any())).thenAnswer((_) => pending.future);

        final change = cubit.selectDuration(120);
        expect(loaded().selectedDurationMinutes, 120);
        expect(loaded().selectedSlot!.endUtc, '2026-11-20T09:00:00.000Z');
        expect(loaded().quote, isNull);
        final request =
            verify(() => quote(captureAny())).captured.last
                as BookingQuoteRequestBody;
        expect(request.endUtc, loaded().selectedSlot!.endUtc);

        pending.complete(const ApiResult.success(_quote));
        await change;
        expect(loaded().quote, _quote);
      },
    );

    test('a slow price for a slot the player left never lands on the new '
        'one', () async {
      final slow = Completer<ApiResult<BookingQuoteResponseModel>>();
      when(() => quote(any())).thenAnswer((call) {
        final body = call.positionalArguments.first as BookingQuoteRequestBody;
        return body.startUtc == _nine
            ? slow.future
            : Future.value(const ApiResult.success(_quote));
      });

      final first = cubit.loadAvailability(_venue);
      await settle();
      await cubit.selectSlot(loaded().currentPitch!.slots[1]);
      slow.complete(
        const ApiResult.success(
          BookingQuoteResponseModel(
            quoteToken: 'stale',
            expiresAtUtc: '2026-11-19T12:15:00Z',
            currency: 'EGP',
            subtotal: 999,
            discount: 0,
            fees: 0,
            total: 999,
            deposit: 0,
            remainingBalance: 999,
            subjectToConfirmation: true,
            confirmationNote: '',
          ),
        ),
      );
      await first;

      expect(loaded().selectedSlot!.startUtc, _ten);
      expect(loaded().quote!.quoteToken, 'q');
      expect(loaded().isQuoting, isFalse);
    });

    test('opening the review without a price asks for it again', () async {
      await cubit.loadAvailability(_venue);
      expect(loaded().quote, isNull, reason: 'the first quote failed');
      when(
        () => quote(any()),
      ).thenAnswer((_) async => const ApiResult.success(_quote));

      await cubit.ensureQuote();

      expect(loaded().quote, _quote);
    });
  });

  group('PitchBookingCubit live slots', () {
    test('follows the day on screen and switches with it', () async {
      await cubit.loadAvailability(_venue);
      final firstDay = realtime.watched.single;

      await cubit.selectDay(1);

      expect(realtime.watched, hasLength(2));
      expect(realtime.left, [firstDay]);
    });

    test('someone else takes the selected slot: it closes and the player is '
        'warned', () async {
      await cubit.loadAvailability(_venue);
      expect(loaded().selectedSlot!.startUtc, _nine);

      realtime.slots.add(_update(_nine, 'held'));
      await settle();

      expect(stateOf(_nine), 1);
      expect(loaded().selectedSlotTaken, isTrue);
    });

    test('another slot closing changes only that slot', () async {
      await cubit.loadAvailability(_venue);

      realtime.slots.add(_update(_ten, 'booked'));
      await settle();

      expect(stateOf(_ten), 2);
      expect(stateOf(_nine), 0);
      expect(loaded().selectedSlotTaken, isFalse);
    });

    test('a freed slot opens again and the warning clears', () async {
      await cubit.loadAvailability(_venue);
      realtime.slots.add(_update(_nine, 'held'));
      await settle();

      realtime.slots.add(_update(_nine, 'free', second: 2));
      await settle();

      expect(stateOf(_nine), 0);
      expect(loaded().selectedSlotTaken, isFalse);
    });

    test('an update older than the last one is ignored', () async {
      await cubit.loadAvailability(_venue);
      realtime.slots.add(_update(_ten, 'held', second: 5));
      await settle();

      realtime.slots.add(_update(_ten, 'free', second: 3));
      await settle();

      expect(stateOf(_ten), 1);
    });

    test('updates for another venue are ignored', () async {
      await cubit.loadAvailability(_venue);

      realtime.slots.add(
        SlotStatusUpdate(
          venueId: 'other-venue',
          pitchId: _pitch,
          startUtc: DateTime.parse(_nine),
          endUtc: DateTime.parse(_ten),
          status: 'booked',
          changedAtUtc: DateTime.utc(2026, 11, 19, 12),
        ),
      );
      await settle();

      expect(stateOf(_nine), 0);
    });

    test('after a reconnect the day reloads and keeps the selection', () async {
      await cubit.loadAvailability(_venue);
      when(
        () => availability(any(), any()),
      ).thenAnswer((_) async => ApiResult.success(_day(ten: 2)));

      realtime.reconnects.add(null);
      await settle();
      await settle();

      expect(stateOf(_ten), 2, reason: 'missed while offline');
      expect(loaded().selectedSlot!.startUtc, _nine);
      verify(() => availability(_venue, any())).called(2);
    });

    test('losing the race marks the slot taken and reloads the day', () async {
      await cubit.loadAvailability(_venue);
      cubit.emit(loaded().copyWith(quote: _quote));
      when(
        () => create(
          body: any(named: 'body'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) async => const ApiResult.failure(_taken));
      when(
        () => availability(any(), any()),
      ).thenAnswer((_) async => ApiResult.success(_day(nine: 1)));

      expect(await cubit.createBookingHold(), isFalse);
      await settle();

      expect(loaded().selectedSlotTaken, isTrue);
      expect(loaded().bookingError, _taken.message);
      expect(stateOf(_nine), 1, reason: 'the day is reloaded as it is now');
    });

    test('my own hold does not warn me about my own slot', () async {
      await cubit.loadAvailability(_venue);
      cubit.emit(loaded().copyWith(isBooking: true));

      realtime.slots.add(_update(_nine, 'held'));
      await settle();

      expect(stateOf(_nine), 1);
      expect(loaded().selectedSlotTaken, isFalse);
    });

    test('closing leaves the venue day', () async {
      await cubit.loadAvailability(_venue);
      final day = realtime.watched.single;

      await cubit.close();

      expect(realtime.left, contains(day));
    });
  });

  group('BookingDetailsCubit live', () {
    test('reloads when its booking changes, not for other bookings', () async {
      final detail = _MockDetail();
      when(() => detail(any())).thenAnswer(
        (_) async => const ApiResult.failure(AppApiFailure(message: 'x')),
      );
      final details = BookingDetailsCubit(
        getBookingDetailUseCase: detail,
        realtime: realtime,
      );
      addTearDown(details.close);
      await details.load('booking-1');

      realtime.bookings.add(
        const BookingStatusUpdate(bookingId: 'booking-2', status: 'Confirmed'),
      );
      await settle();
      verify(() => detail('booking-1')).called(1);

      realtime.bookings.add(
        const BookingStatusUpdate(bookingId: 'booking-1', status: 'Confirmed'),
      );
      await settle();
      verify(() => detail('booking-1')).called(1);
    });
  });
}
