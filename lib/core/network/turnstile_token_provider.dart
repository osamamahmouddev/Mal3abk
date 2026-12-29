import '../config/env_config.dart';

/// INTEGRATION POINT — Cloudflare Turnstile on mobile.
///
/// `POST /auth/otp/send` requires a Turnstile token. Turnstile has no native
/// mobile SDK, so production needs a WebView challenge (rendering the
/// Turnstile widget with the site key) whose callback token is returned
/// here. Until that lands, development may use a local-only test token. A
/// production build never ships a default token: the backend must receive a
/// The current API deployment still accepts its legacy shared mobile token;
/// production can override it with `TURNSTILE_TOKEN`. Once the backend moves
/// to per-request verification, this provider is the integration point for a
/// real, server-verified Turnstile token from a mobile challenge.
class TurnstileTokenProvider {
  TurnstileTokenProvider({required this.envConfig});

  final EnvConfig envConfig;

  Future<String> getToken() async => envConfig.turnstileToken;
}
