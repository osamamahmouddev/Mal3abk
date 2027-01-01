import 'invite_link.dart';

/// Squad campaign links: `https://<api host>/squad-promo/<CODE>` to share, and
/// `malabak://app/squad-promo/<CODE>` from the web page that hands the code to
/// the app.
///
/// A link attributes an account created after it was opened, and shows its
/// team: the player still taps join themselves, signed in.
class SquadPromoDeepLink {
  const SquadPromoDeepLink._();

  static const String segment = 'squad-promo';

  static final RegExp _codePattern = RegExp(r'^[A-F0-9]{32}$');

  /// [raw] trimmed and upper-cased when it has the campaign-code shape, else
  /// null.
  static String? normalize(String? raw) {
    final code = raw?.trim().toUpperCase();
    return code != null && _codePattern.hasMatch(code) ? code : null;
  }

  static String? codeFrom(String? location, {Set<String> webHosts = const {}}) {
    final uri = InviteLink.trustedUri(location, webHosts: webHosts);
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 2 || segments.first != segment) return null;
    return normalize(segments.last);
  }

  /// The link to share for [code] on the API host of [baseUrl].
  static String share(String baseUrl, String code) =>
      InviteLink.build(baseUrl, '/$segment/$code');
}
