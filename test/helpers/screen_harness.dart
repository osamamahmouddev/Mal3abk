import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/app/app_locale.dart';
import 'package:mal3abk/core/config/env_config.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/core/local_storage/auth_token_storage.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/routes/app_navigator.dart';
import 'package:mal3abk/core/routes/app_router.dart';
import 'package:mal3abk/core/services/realtime_service.dart';
import 'package:mal3abk/core/theme/app_theme.dart';
import 'package:mal3abk/core/theme/app_theme_preference.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_preferences_model.dart';
import 'package:mal3abk/features/internal_games/domain/repos/internal_game_preferences_repo.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/whats_new_dialog.dart';
import 'package:mal3abk/features/reference/presentation/cubit/governorates_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'contrast_check.dart';
import 'fake_auth_token_storage.dart';
import 'fake_http_adapter.dart';

/// A phone the screens are checked on.
class ScreenDevice {
  const ScreenDevice(
    this.name,
    this.width,
    this.height, {
    this.textScale = 1,
    this.locale = 'ar',
    this.isDark = false,
  });

  final String name;
  final double width;
  final double height;
  final double textScale;
  final String locale;
  final bool isDark;

  static const ScreenDevice phone = ScreenDevice('phone', 390, 844);
  static const ScreenDevice english = ScreenDevice(
    'english',
    390,
    844,
    locale: 'en',
  );
  static const ScreenDevice small = ScreenDevice('small', 320, 568);
  static const ScreenDevice largeText = ScreenDevice(
    'large_text',
    360,
    740,
    textScale: 1.3,
  );

  static const ScreenDevice dark = ScreenDevice('dark', 390, 844, isDark: true);

  static const List<ScreenDevice> all = [
    phone,
    english,
    small,
    largeText,
    dark,
  ];
}

class _FakeRealtime extends RealtimeService {
  @override
  Stream<SlotStatusUpdate> get slotUpdates => const Stream.empty();
  @override
  Stream<BookingStatusUpdate> get bookingUpdates => const Stream.empty();
  @override
  Stream<void> get reconnected => const Stream.empty();
  @override
  Future<void> watchVenue(String venueId, String date) async {}
  @override
  Future<void> leaveVenue(String venueId, String date) async {}
  @override
  Future<void> connect() async {}
  @override
  Future<void> disconnect() async {}
}

class _FakeGamePreferences implements InternalGamePreferencesRepo {
  @override
  Future<ApiResult<InternalGamePreferencesModel>> load() async =>
      const ApiResult.success(InternalGamePreferencesModel());
  @override
  Future<ApiResult<InternalGamePreferencesModel>> save(
    InternalGamePreferencesModel preferences,
  ) async => ApiResult.success(preferences);
}

/// Opens real screens through the app's own router and service locator, with
/// the API answered in-process, the app's real fonts and a real phone size.
/// Every framework error (a layout overflow too) is collected in [problems].
class ScreenHarness {
  ScreenHarness._();

  static final List<String> problems = [];

  static Future<void> authenticateVenue() => sl<AuthTokenStorage>().saveTokens(
    accessToken: 'venue-test-access',
    refreshToken: 'venue-test-refresh',
    isVenueSession: true,
  );

  /// Set `--dart-define=SCREENSHOT_DIR=<folder>` to also save each screen.
  static const String _screenshotDir = String.fromEnvironment('SCREENSHOT_DIR');

  static final GlobalKey _boundaryKey = GlobalKey();

  static Future<void> setUpAll() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The release highlights would cover the home screen.
    SharedPreferences.setMockInitialValues({WhatsNewDialog.storageKey: true});
    CairoTime.initialize();
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
    await _loadFonts();
    await setupServiceLocator(const DevEnvConfig());
    sl.allowReassignment = true;
    sl.registerLazySingleton<AuthTokenStorage>(
      () => FakeAuthTokenStorage(accessToken: 'a', refreshToken: 'r'),
    );
    sl.registerLazySingleton<RealtimeService>(_FakeRealtime.new);
    sl.registerLazySingleton<InternalGamePreferencesRepo>(
      _FakeGamePreferences.new,
    );
  }

  static void answerWith(ResponseBody Function(RequestOptions) respond) {
    adapter = FakeHttpAdapter(respond);
    _dio.httpClientAdapter = adapter;
    sl.registerSingleton<Dio>(_dio);
  }

  static final Dio _dio = Dio(BaseOptions(baseUrl: 'http://api'));
  static late FakeHttpAdapter adapter;

  static Future<void> _loadFonts() async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>;
    for (final family in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(family['family'] as String);
      for (final font in (family['fonts'] as List).cast<Map>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }

  /// Opens [routeName] on [device]. A [tall] window lays the whole scrolling
  /// page out at once, keeping the phone's own scale.
  static Future<void> open(
    WidgetTester tester,
    ScreenDevice device, {
    required String routeName,
    Object? arguments,
    double? tall,
  }) async {
    // Cached assets belong to the previous test's zone and never complete.
    rootBundle.clear();
    final height = tall ?? device.height;
    tester.view.physicalSize = Size(device.width, height);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = device.textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    AppLocale.update(device.locale);
    AppThemePreference.mode.value = device.isDark
        ? ThemeMode.dark
        : ThemeMode.light;
    addTearDown(() => AppThemePreference.mode.value = ThemeMode.light);

    final locale = Locale(device.locale);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: EasyLocalization(
          key: UniqueKey(),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/translations',
          fallbackLocale: locale,
          startLocale: locale,
          saveLocale: false,
          child: ScreenUtilPlusInit(
            designSize: Size(390, 844 * height / device.height),
            minTextAdapt: true,
            builder: (context, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorKey: AppNavigator.navigatorKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: AppThemePreference.mode.value,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              builder: (context, child) => BlocProvider<GovernoratesCubit>(
                create: (_) => sl<GovernoratesCubit>()..load(),
                child: child,
              ),
              onGenerateInitialRoutes: (_) => [
                AppRouter.onGenerateRoute(
                  RouteSettings(name: routeName, arguments: arguments),
                ),
              ],
              onGenerateRoute: AppRouter.onGenerateRoute,
              initialRoute: routeName,
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  /// Lets the fake API answer and the animations finish. Not
  /// `pumpAndSettle`: a loading spinner would never settle.
  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Runs [body] while collecting framework errors, then closes the screen
  /// and returns what went wrong on it. The test binding gets its own error
  /// handler back whatever happens.
  static Future<List<String>> collectProblems(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    problems.clear();
    final reportError = FlutterError.onError;
    FlutterError.onError = (details) {
      final where = details
          .toString()
          .split('\n')
          .where((l) => l.contains('.dart:') && l.contains('lib/'))
          .take(1)
          .join();
      problems.add('${details.exceptionAsString().split('\n').first} $where');
    };
    debugDisableShadows = false;
    try {
      await body();
      problems.addAll(_untranslated(tester));
    } finally {
      // Dispose the page first, so its timers don't outlive the test.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      FlutterError.onError = reportError;
      debugDisableShadows = true;
    }
    return List.of(problems);
  }

  /// Translation keys shown as they are, because the text is missing.
  static Iterable<String> _untranslated(WidgetTester tester) {
    final roots =
        (jsonDecode(File('assets/translations/ar.json').readAsStringSync())
                as Map<String, dynamic>)
            .keys
            .join('|');
    final key = RegExp('(?<![\\w.@/])($roots)(\\.\\w+)+(?![\\w@])');
    return {
      for (final text in tester.widgetList<RichText>(find.byType(RichText)))
        ...key.allMatches(text.text.toPlainText()).map((m) => m[0]!),
    }.map((key) => 'missing text: $key');
  }

  /// Texts and icons on the open screen that are too close in colour to what
  /// is painted behind them.
  static Future<List<String>> hardToRead(WidgetTester tester) async =>
      (await tester.runAsync(
        () => findHardToRead(
          _boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary,
        ),
      ))!;

  static Future<void> screenshot(WidgetTester tester, String name) async {
    if (_screenshotDir.isEmpty) return;
    await tester.runAsync(() async {
      final boundary =
          _boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final file = File('$_screenshotDir/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    });
  }
}
