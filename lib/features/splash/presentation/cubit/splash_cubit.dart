import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/config/app_version_checker.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/security/biometric_lock.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/use_cases/check_auth_status_use_case.dart';
import '../../domain/use_cases/get_minimum_supported_version_use_case.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState>
    with SafeEmitCubitMixin<SplashState> {
  SplashCubit({
    required this.checkAuthStatusUseCase,
    this.getMinimumSupportedVersionUseCase,
    required this.biometricLock,
    this.delay = const Duration(milliseconds: 4200),
  }) : super(const SplashState.initial());

  final CheckAuthStatusUseCase checkAuthStatusUseCase;
  final GetMinimumSupportedVersionUseCase? getMinimumSupportedVersionUseCase;
  final BiometricLock biometricLock;
  final Duration delay;

  bool _isVenue = false;
  bool _shouldShowFirstRunOnboarding = false;
  bool _forceUpdateRequired = false;

  bool get shouldShowFirstRunOnboarding => _shouldShowFirstRunOnboarding;
  bool get forceUpdateRequired => _forceUpdateRequired;

  Future<void> checkAuth() async {
    emitIfOpen(const SplashState.loading());
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    try {
      String? minimumVersion;
      final versionUseCase = getMinimumSupportedVersionUseCase;
      if (versionUseCase != null) {
        final versionResult = await versionUseCase.call();
        versionResult.when(
          success: (value) => minimumVersion = value,
          failure: (_) {},
        );
      }
      final supportedVersion = minimumVersion;
      if (supportedVersion != null && supportedVersion != '0.0.0') {
        final installedVersion = (await PackageInfo.fromPlatform()).version;
        _forceUpdateRequired = AppVersionChecker.isUpdateRequired(
          currentVersion: installedVersion,
          minSupportedVersion: supportedVersion,
        );
      }
    } catch (_) {
      // A temporary status endpoint outage must not lock existing users out.
      _forceUpdateRequired = false;
    }
    if (_forceUpdateRequired) {
      emitIfOpen(const SplashState.unauthenticated());
      return;
    }
    final isAuthed = await checkAuthStatusUseCase();
    if (isAuthed) {
      _isVenue = await checkAuthStatusUseCase.isVenueSession();
      final locked =
          await biometricLock.isEnabled() && await biometricLock.isAvailable();
      emitIfOpen(
        locked
            ? const SplashState.locked()
            : SplashState.authenticated(isVenue: _isVenue),
      );
    } else {
      final hasSeenOnboarding = await checkAuthStatusUseCase
          .hasSeenFirstRunOnboarding();
      _shouldShowFirstRunOnboarding = !hasSeenOnboarding;
      if (_shouldShowFirstRunOnboarding) {
        await checkAuthStatusUseCase.markFirstRunOnboardingSeen();
      }
      emitIfOpen(const SplashState.unauthenticated());
    }
  }

  Future<void> unlock(String reason) async {
    if (state is! SplashLocked) return;
    if (await biometricLock.authenticate(reason)) {
      emitIfOpen(SplashState.authenticated(isVenue: _isVenue));
    }
  }
}
