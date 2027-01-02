import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/features/home/presentation/screens/home_screen.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/main_shell_scope_widget.dart';
import 'package:mal3abk/features/profile/presentation/widgets/profile_squad_promo_focus_button_widget.dart';
import 'package:mal3abk/features/squad_promo/presentation/screens/squad_promo_screen.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_coupon_banner_widget.dart';

import '../../helpers/player_api_fixtures.dart';
import '../../helpers/screen_harness.dart';

void main() {
  setUpAll(ScreenHarness.setUpAll);

  testWidgets('profile shows one squad promo entry in the header', (
    tester,
  ) async {
    ScreenHarness.answerWith(const PlayerApiFixtures().respond);
    await ScreenHarness.open(
      tester,
      ScreenDevice.phone,
      routeName: AppRoutes.main,
      tall: 2600,
    );
    MainShellScopeWidget.switchTab(tester.element(find.byType(HomeScreen)), 4);
    await ScreenHarness.settle(tester);

    expect(find.byType(ProfileSquadPromoFocusButtonWidget), findsOneWidget);
    expect(find.byType(SquadPromoCouponBannerWidget), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(SquadPromoCouponBannerWidget));
    await ScreenHarness.settle(tester);
    expect(find.byType(SquadPromoScreen), findsOneWidget);
  });
}
