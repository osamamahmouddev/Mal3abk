import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/core/local_storage/auth_token_storage.dart';
import 'package:mal3abk/core/routes/app_navigator.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/widgets/custom_bottom_modal_widget.dart';
import 'package:mal3abk/core/widgets/login_required_bottom_sheet.dart';
import 'package:mal3abk/features/auth/data/models/verify_otp_response_model.dart';
import 'package:mal3abk/features/auth/presentation/cubit/verify_otp_cubit.dart';
import 'package:mal3abk/features/auth/presentation/cubit/verify_otp_state.dart';
import 'package:mal3abk/features/auth/presentation/screens/login_screen.dart';
import 'package:mal3abk/features/auth/presentation/widgets/send_otp_bloc_listener.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_cubit.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_state.dart';
import 'package:mal3abk/features/explore/presentation/screens/explore_list_screen.dart';
import 'package:mal3abk/features/explore/presentation/screens/pitch_and_time_screen.dart';
import 'package:mal3abk/features/explore/presentation/widgets/pitch_and_time_loaded_widget.dart';
import 'package:mal3abk/features/main_shell/presentation/screens/main_shell_screen.dart';
import 'package:mal3abk/features/onboarding/presentation/screens/profile_setup_screen.dart';

import '../../../helpers/fake_auth_token_storage.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/player_api_fixtures.dart';
import '../../../helpers/screen_harness.dart';

/// A guest browses with no signed-in home behind them. Signing in to book must
/// bring them back to the same slot, and the home must be there afterwards.
void main() {
  setUpAll(ScreenHarness.setUpAll);

  late FakeAuthTokenStorage session;

  setUp(() async {
    session = sl<AuthTokenStorage>() as FakeAuthTokenStorage;
    await session.clear();
    const fixtures = PlayerApiFixtures();
    ScreenHarness.answerWith(
      (options) =>
          options.path == '/api/v1/bookings/quote' &&
              session.refreshToken.isEmpty
          ? FakeHttpAdapter.json(401, {'title': 'Unauthorized', 'status': 401})
          : fixtures.respond(options),
    );
  });

  tearDown(() async {
    AppNavigator.reset();
    await session.saveTokens(accessToken: 'a', refreshToken: 'r');
  });

  NavigatorState navigator() => AppNavigator.navigatorKey.currentState!;

  Future<void> openPickerAsGuest(WidgetTester tester) async {
    await ScreenHarness.open(
      tester,
      ScreenDevice.phone,
      routeName: AppRoutes.exploreList,
    );
    expect(find.byType(ExploreListScreen), findsOneWidget);
    navigator().pushNamed(
      AppRoutes.pitchAndTime,
      arguments: const PitchAndTimeArgs(venueId: 'v1', venueName: 'النجوم'),
    );
    await ScreenHarness.settle(tester);
    // The price needs an account: the sheet asks to sign in.
    navigator().pop(LoginRequiredAction.signIn);
    await ScreenHarness.settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  }

  Future<void> signIn(WidgetTester tester, {required bool isNewUser}) async {
    await session.saveTokens(accessToken: 'a', refreshToken: 'r');
    tester
        .element(find.byType(SendOtpBlocListener))
        .read<VerifyOtpCubit>()
        .emit(
          VerifyOtpState.success(
            VerifyOtpResponseModel(
              userId: 'u1',
              phoneNumber: '+201000000000',
              fullName: 'Player',
              roles: const ['Player'],
              isNewUser: isNewUser,
            ),
          ),
        );
    await ScreenHarness.settle(tester);
  }

  void expectPricedPicker(WidgetTester tester) {
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(MainShellScreen), findsNothing);
    final state = tester
        .element(find.byType(PitchAndTimeLoadedWidget))
        .read<PitchBookingCubit>()
        .state;
    expect((state as PitchBookingLoaded).quote, isNotNull);
  }

  Future<void> expectHomeAfterBack(WidgetTester tester) async {
    navigator().pop();
    await ScreenHarness.settle(tester);
    await ScreenHarness.settle(tester);
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(navigator().canPop(), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('a returning player goes back to the booking, then home', (
    tester,
  ) async {
    await openPickerAsGuest(tester);
    await signIn(tester, isNewUser: false);
    expectPricedPicker(tester);
    await expectHomeAfterBack(tester);
  });

  testWidgets('a new player finishes the profile, then the booking', (
    tester,
  ) async {
    await openPickerAsGuest(tester);
    await signIn(tester, isNewUser: true);
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
    navigator().pop();
    await ScreenHarness.settle(tester);
    expectPricedPicker(tester);
    await expectHomeAfterBack(tester);
  });

  testWidgets('another day asks to sign in once, not twice', (tester) async {
    await ScreenHarness.open(
      tester,
      ScreenDevice.phone,
      routeName: AppRoutes.exploreList,
    );
    navigator().pushNamed(
      AppRoutes.pitchAndTime,
      arguments: const PitchAndTimeArgs(venueId: 'v1', venueName: 'النجوم'),
    );
    await ScreenHarness.settle(tester);
    final sheet = find.byType(CustomBottomModalWidget, skipOffstage: false);
    expect(sheet, findsOneWidget);
    navigator().pop();
    await ScreenHarness.settle(tester);
    expect(sheet, findsNothing);

    unawaited(
      tester
          .element(find.byType(PitchAndTimeLoadedWidget))
          .read<PitchBookingCubit>()
          .selectDay(2),
    );
    await ScreenHarness.settle(tester);
    expect(sheet, findsOneWidget);
    navigator().pop();
    await ScreenHarness.settle(tester);
    expect(sheet, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a guest who does not sign in keeps exploring', (tester) async {
    await openPickerAsGuest(tester);
    navigator().popUntil((route) => route.isFirst);
    await ScreenHarness.settle(tester);
    expect(find.byType(ExploreListScreen), findsOneWidget);
    expect(find.byType(MainShellScreen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  test('a sign-in resumes only for the role that was asked for', () {
    const player = LoginRouteArguments(resumeCurrentRoute: true);
    const owner = LoginRouteArguments(
      resumeCurrentRoute: true,
      isVenueLogin: true,
    );
    expect(player.resumesFor(asVenue: false), isTrue);
    expect(player.resumesFor(asVenue: true), isFalse);
    expect(owner.resumesFor(asVenue: true), isTrue);
    expect(owner.resumesFor(asVenue: false), isFalse);
    expect(const LoginRouteArguments().resumesFor(asVenue: false), isFalse);
  });
}
