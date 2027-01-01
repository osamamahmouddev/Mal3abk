import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/booking/data/models/booking_status.dart';
import 'package:mal3abk/features/booking/data/models/create_booking_response_model.dart';
import 'package:mal3abk/features/booking/presentation/widgets/booking_review_bloc_builder.dart';
import 'package:mal3abk/features/explore/data/models/venue_availability_model.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_cubit.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_state.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPitchBookingCubit extends Mock implements PitchBookingCubit {}

const _slot = SlotModel(
  startUtc: '2026-11-17T17:00:00Z',
  endUtc: '2026-11-17T18:00:00Z',
  startLocal: '19:00',
  endLocal: '20:00',
  state: 0,
);

PitchBookingLoaded _loaded({CreateBookingResponseModel? created}) =>
    PitchBookingLoaded(
      availability: const VenueAvailabilityModel(
        venueId: 'venue-1',
        businessDate: '2026-11-17',
        currency: 'EGP',
        generatedAtUtc: '2026-11-17T10:00:00Z',
        pitches: [
          PitchSlotsModel(
            pitchId: 'pitch-1',
            name: 'الملعب الرئيسي',
            slotMinutes: 60,
            incrementMinutes: 60,
            slots: [_slot],
          ),
        ],
      ),
      selectedPitchIndex: 0,
      selectedDayIndex: 0,
      selectedSlot: _slot,
      createdBooking: created,
    );

const _booking = CreateBookingResponseModel(
  bookingId: 'b1',
  bookingReference: 'MLB-1',
  venueId: 'venue-1',
  pitchId: 'pitch-1',
  startUtc: '2026-11-17T17:00:00Z',
  endUtc: '2026-11-17T18:00:00Z',
  status: BookingStatus.pendingDeposit,
  holdExpiresAtUtc: '2026-11-19T12:30:00Z',
  totalPrice: 400,
  depositAmount: 120,
  currency: 'EGP',
);

/// A player who cancels from the deposit page and books again from the same
/// slots must not be sent back to the cancelled booking.
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    CairoTime.initialize();
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('the deposit page opens once, and coming back from it starts a '
      'new booking', (tester) async {
    final states = StreamController<PitchBookingState>.broadcast();
    addTearDown(states.close);
    var current = _loaded();
    final cubit = _MockPitchBookingCubit();
    when(() => cubit.state).thenAnswer((_) => current);
    when(() => cubit.stream).thenAnswer((_) => states.stream);
    when(cubit.close).thenAnswer((_) async {});
    when(cubit.startNextBooking).thenAnswer((_) async {});
    void emit(PitchBookingLoaded state) => states.add(current = state);

    // The test font draws every glyph as a full square, so long Arabic rows
    // overflow here though they fit on a phone; only that is ignored.
    final reportError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed')) {
        reportError?.call(details);
      }
    };
    addTearDown(() => FlutterError.onError = reportError);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The review's price placeholder never stops moving, so wait for the page
    // change only.
    Future<void> pages() async {
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }

    final navigator = GlobalKey<NavigatorState>();
    var depositPages = 0;
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar')],
        path: 'assets/translations',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('ar'),
        useOnlyLangCode: true,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            navigatorKey: navigator,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const Scaffold(body: Text('slots')),
            onGenerateRoute: (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) {
                if (settings.name == AppRoutes.depositInstructions) {
                  return const Scaffold(body: Text('deposit'));
                }
                return BlocProvider<PitchBookingCubit>.value(
                  value: cubit,
                  child: BookingReviewBlocBuilder(
                    agreedToPolicy: true,
                    onAgreedChanged: (_) {},
                  ),
                );
              },
            ),
            navigatorObservers: [
              _Replacements((route) {
                if (route.settings.name == AppRoutes.depositInstructions) {
                  depositPages++;
                }
              }),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && find.text('slots').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    unawaited(navigator.currentState!.pushNamed(AppRoutes.bookingReview));
    await pages();

    emit(_loaded(created: _booking));
    // The live update of the player's own slot lands right after.
    emit(_loaded(created: _booking));
    await pages();
    expect(find.text('deposit'), findsOneWidget);
    expect(depositPages, 1);
    verifyNever(cubit.startNextBooking);

    navigator.currentState!.pop();
    await pages();
    expect(find.text('slots'), findsOneWidget);
    verify(cubit.startNextBooking).called(1);
  });
}

class _Replacements extends NavigatorObserver {
  _Replacements(this.onReplace);

  final void Function(Route<dynamic> route) onReplace;

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) onReplace(newRoute);
  }
}
