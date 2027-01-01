import 'dart:async';

import 'package:easy_localization/easy_localization.dart';

import 'core/localization/generated/codegen_loader.g.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/env_config.dart';
import 'core/di/service_locator.dart';
import 'core/offline/network_status.dart';
import 'core/local_storage/auth_token_storage.dart';
import 'core/local_storage/pending_squad_promo_attribution.dart';
import 'core/routes/invite_link_observer.dart';
import 'core/routes/squad_promo_invite_navigator.dart';
import 'core/security/app_attestation_provider.dart';
import 'core/services/crash_reporter.dart';
import 'core/services/push_notification_service.dart';
import 'core/styles/app_colors.dart';
import 'core/theme/app_theme_preference.dart';
import 'core/utils/app_bloc_observer.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/cairo_time.dart';
import 'mal3abk_app.dart';
import 'core/styles/app_icons.dart';

Future<void> mainCommon(EnvConfig envConfig) async {
  WidgetsFlutterBinding.ensureInitialized();
  CairoTime.initialize();

  // Keep unknown release hosts HTTPS-only. The current MonsterASP deployment
  // is a known HTTP-only legacy host and must be migrated before store release.
  if (!envConfig.isDebug && !envConfig.baseUrl.startsWith('https://')) {
    final isKnownLegacyHost =
        envConfig.baseUrl.contains('runasp.net') ||
        envConfig.baseUrl.contains('siteasp.net');
    if (!isKnownLegacyHost) {
      throw StateError('Release builds need an HTTPS API address.');
    }
  }

  // Global uncaught error hooks: printed in debug, sent to Crashlytics in
  // release.
  Bloc.observer = const AppBlocObserver();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    CrashReporter.recordFlutterError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Uncaught error', error: error, stackTrace: stack, fatal: true);
    return true;
  };

  if (!envConfig.isDebug) {
    ErrorWidget.builder = (details) {
      var message = 'common.unexpected_error';
      try {
        message = message.tr();
      } catch (_) {
        // Translations not loaded yet: the key is still better than a crash.
      }
      return Material(
        color: Colors.transparent,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.errorOutline,
                  color: AppColors.redAccentText,
                  size: 36,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 8),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    // No ScreenUtil here: this must render even when the
                    // failure happened before it was set up.
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    };
  }

  try {
    await Firebase.initializeApp();
  } on Exception catch (e) {
    AppLogger.w('Firebase is not available: ${e.runtimeType}');
  }
  // Crash reporting is observability only; it must never delay the first
  // frame. Firebase is already initialized above, so start it in the
  // background while the app renders its splash/initial route.
  unawaited(
    CrashReporter.initialize(enabled: !envConfig.isDebug && !kDebugMode),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await EasyLocalization.ensureInitialized();
  await setupServiceLocator(envConfig);
  await sl<AppAttestationProvider>().activate();
  unawaited(sl<NetworkStatus>().start());

  await PendingSquadPromoAttribution.restore();
  final squadPromoInvites = SquadPromoInviteNavigator(
    tokenStorage: sl<AuthTokenStorage>(),
  )..start();

  // Before the app's own route handling, so invite links are taken first.
  WidgetsBinding.instance.addObserver(
    InviteLinkObserver(
      webHosts: {Uri.parse(envConfig.baseUrl).host},
      onSquadPromoCode: squadPromoInvites.onLink,
    ),
  );

  // Push setup asks for permission and talks to the network; it must not
  // hold the first frame back. It reports its own failures.
  unawaited(sl<PushNotificationService>().initialize());

  await AppThemePreference.load();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      path: 'assets/translations',
      assetLoader: const CodegenLoader(),
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: const Mal3abkApp(),
    ),
  );
}
