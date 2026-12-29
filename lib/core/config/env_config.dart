abstract class EnvConfig {
  /// Test phone number reserved for Apple App Store / test review that bypasses Firebase SMS.
  static const String reviewTestPhoneNumber = '+201000000999';

  String get baseUrl;
  String get envName;
  bool get isDebug;

  /// Turnstile token sent with `POST /auth/otp/send` until the mobile
  /// Turnstile challenge is integrated (see `TurnstileTokenProvider`).
  String get turnstileToken;

  /// Whether Firebase texts the sign-in code (the API sends its own code when
  /// Firebase cannot). Override with `--dart-define=FIREBASE_PHONE_AUTH=...`.
  bool get useFirebasePhoneAuth;
}

/// The `dev` flavor: talks to the staging server on MonsterASP by default,
/// or localhost/emulator when overridden via `--dart-define=BASE_URL=...`.
class DevEnvConfig implements EnvConfig {
  const DevEnvConfig();

  static const String _baseUrlOverride = String.fromEnvironment('BASE_URL');

  /// The current staging server is HTTP-only. Migrate it to HTTPS before the
  /// next production release.
  @override
  String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    return 'http://mal3abk-staging.runasp.net';
  }

  @override
  String get envName => 'dev';

  @override
  bool get isDebug => true;

  @override
  String get turnstileToken => const String.fromEnvironment(
    'TURNSTILE_TOKEN',
    defaultValue: 'dev-mobile-turnstile',
  );

  /// Off by default: staging/local sign-in reads the API's code from logs/SMS gateway.
  @override
  bool get useFirebasePhoneAuth =>
      const bool.fromEnvironment('FIREBASE_PHONE_AUTH');
}

/// The `staging` flavor: explicitly named alias for staging server.
class StagingEnvConfig implements EnvConfig {
  const StagingEnvConfig();

  static const String _baseUrlOverride = String.fromEnvironment('BASE_URL');

  @override
  String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    return 'http://mal3abk-staging.runasp.net';
  }

  @override
  String get envName => 'staging';

  @override
  bool get isDebug => true;

  @override
  String get turnstileToken => const String.fromEnvironment(
    'TURNSTILE_TOKEN',
    defaultValue: 'dev-mobile-turnstile',
  );

  @override
  bool get useFirebasePhoneAuth =>
      const bool.fromEnvironment('FIREBASE_PHONE_AUTH');
}

/// The `prod` flavor: the live server.
class ProdEnvConfig implements EnvConfig {
  const ProdEnvConfig();

  static const String _baseUrlOverride = String.fromEnvironment('BASE_URL');

  /// The current live server is HTTP-only. Migrate it to HTTPS before
  /// shipping a production release.
  @override
  String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    return 'http://mal3abk.runasp.net';
  }

  @override
  String get envName => 'prod';

  @override
  bool get isDebug => false;

  @override
  String get turnstileToken =>
      // The live API currently accepts the shared mobile token used by the
      // existing OTP flow. Keep it overridable for the real Turnstile
      // challenge when the backend is migrated to per-request tokens.
      const String.fromEnvironment(
        'TURNSTILE_TOKEN',
        defaultValue: 'dev-mobile-turnstile',
      );

  /// Off: the API sends the sign-in code (WhatsApp through CodeFiye on the
  /// live server), the same channel as phone change and step-up codes.
  /// `--dart-define=FIREBASE_PHONE_AUTH=true` switches back to Firebase SMS.
  @override
  bool get useFirebasePhoneAuth =>
      const bool.fromEnvironment('FIREBASE_PHONE_AUTH');
}
