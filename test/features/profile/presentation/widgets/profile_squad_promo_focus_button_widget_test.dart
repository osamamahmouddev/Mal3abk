import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/widgets/focus_glow_border_widget.dart';
import 'package:mal3abk/features/profile/presentation/widgets/profile_squad_promo_focus_button_widget.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_coupon_banner_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('shows the shared focus glow and opens squad promo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        useOnlyLangCode: true,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(body: ProfileSquadPromoFocusButtonWidget()),
            routes: {
              '/squad-promo': (_) =>
                  const Scaffold(body: Text('Squad promo destination')),
            },
          ),
        ),
      ),
    );

    for (
      var attempt = 0;
      attempt < 20 && find.byType(FocusGlowBorderWidget).evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(FocusGlowBorderWidget), findsOneWidget);
    expect(find.byType(SquadPromoCouponBannerWidget), findsOneWidget);
    expect(find.text('Squad promo code'), findsOneWidget);
    expect(find.text("On your team's next booking"), findsOneWidget);
    await tester.tap(find.byType(SquadPromoCouponBannerWidget));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Squad promo destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
