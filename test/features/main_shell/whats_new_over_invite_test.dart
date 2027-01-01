import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/local_storage/auth_token_storage.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/core/local_storage/pending_squad_promo_attribution.dart';
import 'package:mal3abk/core/routes/app_navigator.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/routes/squad_promo_invite_navigator.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/whats_new_dialog.dart';
import 'package:mal3abk/features/teams/presentation/screens/join_team_by_code_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/player_api_fixtures.dart';
import '../../helpers/screen_harness.dart';

void main() {
  setUpAll(ScreenHarness.setUpAll);

  setUp(() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(WhatsNewDialog.storageKey, false);
    ScreenHarness.answerWith(const PlayerApiFixtures().respond);
  });

  tearDown(() {
    AppNavigator.reset();
    PendingSquadPromoAttribution.clear();
  });

  Future<void> openShell(WidgetTester tester) async {
    await ScreenHarness.open(
      tester,
      ScreenDevice.phone,
      routeName: AppRoutes.main,
    );
    await tester.pump(const Duration(seconds: 1));
    await ScreenHarness.settle(tester);
  }

  testWidgets('a new player sees the release news on the home screen', (
    tester,
  ) async {
    await openShell(tester);

    expect(find.byType(WhatsNewDialog), findsOneWidget);
  });

  testWidgets('the news does not cover the team of an invite link', (
    tester,
  ) async {
    PendingSquadPromoAttribution.capture('0123456789ABCDEF0123456789ABCDEF');
    final invites = SquadPromoInviteNavigator(
      tokenStorage: sl<AuthTokenStorage>(),
    )..start();
    addTearDown(invites.stop);

    await openShell(tester);

    expect(find.byType(JoinTeamByCodeScreen), findsOneWidget);
    expect(find.byType(WhatsNewDialog), findsNothing);
  });
}
