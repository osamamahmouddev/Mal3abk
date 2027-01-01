import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/widgets/custom_card_widget.dart';
import 'package:mal3abk/core/widgets/glow_border_painter.dart';
import 'package:mal3abk/features/home/presentation/screens/home_screen.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/main_shell_scope_widget.dart';
import 'package:mal3abk/features/profile/presentation/screens/my_profile_screen.dart';
import 'package:mal3abk/features/squad_promo/presentation/screens/squad_promo_screen.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_profile_card_widget.dart';

import '../../../../helpers/player_api_fixtures.dart';
import '../../../../helpers/screen_harness.dart';

void main() {
  setUpAll(ScreenHarness.setUpAll);

  testWidgets('is the last item of Profile, glows, and opens the screen', (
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

    final card = find.byType(SquadPromoProfileCardWidget);
    final top = tester.getTopLeft(card).dy;
    final others = find.descendant(
      of: find.byType(MyProfileScreen),
      matching: find.byType(CustomCardWidget),
    );
    for (final element in others.evaluate()) {
      final bottom = tester.getBottomLeft(find.byWidget(element.widget)).dy;
      expect(bottom, lessThanOrEqualTo(top));
    }

    double progress() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: card,
                        matching: find.byWidgetPredicate(
                          (w) =>
                              w is CustomPaint &&
                              w.foregroundPainter is GlowBorderPainter,
                        ),
                      ),
                    )
                    .foregroundPainter!
                as GlowBorderPainter)
            .progress;
    final before = progress();
    await tester.pump(const Duration(milliseconds: 700));
    expect(progress(), isNot(before), reason: 'the light keeps moving');

    await tester.tap(card);
    await ScreenHarness.settle(tester);
    expect(find.byType(SquadPromoScreen), findsOneWidget);
  });
}
