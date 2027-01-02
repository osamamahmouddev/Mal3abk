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

  const code = '0123456789ABCDEF0123456789ABCDEF';
  const link = 'https://mal3abk.app/squad-promo/$code';

  Future<void> pumpCard(WidgetTester tester) async {
    // Cached assets belong to the previous test's zone and never complete.
    rootBundle.clear();
    tester.view.physicalSize = const Size(320, 700);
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
            home: const Scaffold(
              body: SquadPromoInviteCardWidget(
                code: code,
                shareBaseUrl: 'https://mal3abk.app',
                isCreating: false,
                message: null,
              ),
            ),
          ),
        ),
      ),
    );
    for (
      var attempt = 0;
      attempt < 20 && find.text('Send the link').evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  void onShare(Future<Object?> Function(MethodCall call) handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, handler);

  testWidgets('shares one text that carries the link', (tester) async {
    final shared = <Map<Object?, Object?>>[];
    onShare((call) async {
      shared.add(call.arguments as Map<Object?, Object?>);
      return 'com.whatsapp';
    });
    await pumpCard(tester);

    await tester.tap(find.text('Send the link'));
    await tester.pump();

    expect(shared.single['text'], contains(link));
    expect(shared.single['uri'], isNull);
    expect(find.textContaining('Could not open sharing'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('copies the link', (tester) async {
    String? copied;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pumpCard(tester);

    await tester.tap(find.text('Copy link'));
    await tester.pump();

    expect(copied, link);
  });

  testWidgets('shows localized feedback when the system share sheet fails', (
    tester,
  ) async {
    onShare((_) async => throw PlatformException(code: 'share_failed'));
    await pumpCard(tester);

    await tester.tap(find.text('Send the link'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Could not open sharing. Copy the link and send it instead.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
