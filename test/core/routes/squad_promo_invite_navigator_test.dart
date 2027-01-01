import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/local_storage/auth_token_storage.dart';
import 'package:mal3abk/core/local_storage/pending_squad_promo_attribution.dart';
import 'package:mal3abk/core/routes/app_navigator.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/routes/squad_promo_invite_navigator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockTokenStorage extends Mock implements AuthTokenStorage {}

void main() {
  const code = '0123456789ABCDEF0123456789ABCDEF';
  late _MockTokenStorage storage;
  late SquadPromoInviteNavigator invites;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppNavigator.reset();
    PendingSquadPromoAttribution.clear();
    storage = _MockTokenStorage();
    invites = SquadPromoInviteNavigator(tokenStorage: storage);
  });
  tearDown(() {
    invites.stop();
    AppNavigator.reset();
    PendingSquadPromoAttribution.clear();
  });

  void signedIn(bool value) =>
      when(() => storage.hasSession()).thenAnswer((_) async => value);

  Future<List<RouteSettings>> pumpApp(WidgetTester tester) async {
    final opened = <RouteSettings>[];
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: AppNavigator.navigatorKey,
        onGenerateRoute: (settings) {
          opened.add(settings);
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Placeholder(),
          );
        },
      ),
    );
    opened.clear();
    return opened;
  }

  testWidgets('a new player signs up first, then sees the team', (
    tester,
  ) async {
    final opened = await pumpApp(tester);
    signedIn(true);
    invites.start();

    await invites.onLink(code);
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(PendingSquadPromoAttribution.code, code, reason: 'for sign-up');

    AppNavigator.onShellReady();
    await tester.pumpAndSettle();

    expect(opened.single.name, AppRoutes.joinTeamByCode);
    expect(opened.single.arguments, code);
    expect(PendingSquadPromoAttribution.code, isNull);
  });

  testWidgets('a signed-in player goes straight to the team', (tester) async {
    final opened = await pumpApp(tester);
    signedIn(true);
    AppNavigator.onShellReady();

    await invites.onLink(code);
    await tester.pumpAndSettle();

    expect(opened.single.name, AppRoutes.joinTeamByCode);
    expect(opened.single.arguments, code);
  });

  testWidgets('a guest is asked to sign in and the invite is kept', (
    tester,
  ) async {
    final opened = await pumpApp(tester);
    signedIn(false);
    AppNavigator.onShellReady();

    await invites.onLink(code);
    await tester.pumpAndSettle();

    expect(opened.single.name, AppRoutes.login);
    expect(PendingSquadPromoAttribution.code, code);
  });

  testWidgets('going back to browsing as a guest does not loop to sign-in', (
    tester,
  ) async {
    final opened = await pumpApp(tester);
    signedIn(false);
    invites.start();
    await invites.onLink(code);

    AppNavigator.onShellReady();
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(PendingSquadPromoAttribution.code, code);
  });

  test('the invite survives closing the app', () async {
    SharedPreferences.setMockInitialValues({
      PendingSquadPromoAttribution.storageKey: code,
    });

    await PendingSquadPromoAttribution.restore();

    expect(PendingSquadPromoAttribution.code, code);
  });

  test('a saved value of the wrong shape is ignored', () async {
    SharedPreferences.setMockInitialValues({
      PendingSquadPromoAttribution.storageKey: '../x',
    });

    await PendingSquadPromoAttribution.restore();

    expect(PendingSquadPromoAttribution.code, isNull);
  });
}
