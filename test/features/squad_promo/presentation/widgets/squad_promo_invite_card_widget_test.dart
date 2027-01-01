import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_invite_card_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(shareChannel, null);
  });

  testWidgets('shows localized feedback when the system share sheet fails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(shareChannel, (_) async {
          throw PlatformException(code: 'share_failed');
        });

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
            home: const Scaffold(
              body: SquadPromoInviteCardWidget(
                code: 'campaign-code',
                shareBaseUrl: 'https://mal3abk.app',
                message: null,
              ),
            ),
          ),
        ),
      ),
    );

    for (
      var attempt = 0;
      attempt < 20 && find.text('Share invite link').evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('Share invite link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Could not open sharing options. Please try again.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
