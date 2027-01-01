/// Campaign links carry attribution only. They never grant team membership.
class SquadPromoDeepLink {
  const SquadPromoDeepLink._();

  static const Set<String> appSchemes = {
    'malabak',
    'malabak-dev',
    'malabak-staging',
  };
  static final RegExp _codePattern = RegExp(r'^[A-F0-9]{32}$');

  static String? codeFrom(String? location, {Set<String> webHosts = const {}}) {
    if (location == null || location.isEmpty) return null;
    final uri = Uri.tryParse(location);
    if (uri == null || uri.userInfo.isNotEmpty) return null;
    final scheme = uri.scheme.toLowerCase();
    final trusted =
        uri.hasScheme &&
        (appSchemes.contains(scheme)
            ? uri.host == 'app'
            : (scheme == 'https' || scheme == 'http') &&
                  webHosts.contains(uri.host));
    if (!trusted) return null;
    final segments = uri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (segments.length != 2 || segments.first != 'squad-promo') return null;
    final code = segments.last.toUpperCase();
    return _codePattern.hasMatch(code) ? code : null;
  }
}
