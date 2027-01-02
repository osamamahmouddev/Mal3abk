import '../../../../core/local_storage/auth_token_storage.dart';
import '../../../../core/local_storage/secure_storage.dart';
import '../../domain/repos/splash_repo.dart';

class SplashRepoImpl implements SplashRepo {
  static const String _firstRunOnboardingSeenKey =
      'first_run_onboarding_seen_v1';

  SplashRepoImpl({required this.tokenStorage});

  final AuthTokenStorage tokenStorage;

  @override
  Future<bool> isAuthenticated() async {
    return tokenStorage.hasSession();
  }

  @override
  Future<bool> isVenueSession() => tokenStorage.isVenueSession();

  @override
  Future<bool> hasSeenFirstRunOnboarding() =>
      SharedPrefHelper.getBool(_firstRunOnboardingSeenKey);

  @override
  Future<void> markFirstRunOnboardingSeen() =>
      SharedPrefHelper.setData(_firstRunOnboardingSeenKey, true);
}
