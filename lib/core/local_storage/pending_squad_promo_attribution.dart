/// Holds the campaign attribution until a successful authentication request.
class PendingSquadPromoAttribution {
  PendingSquadPromoAttribution._();

  static String? _code;

  static String? get code => _code;

  static void capture(String code) {
    _code = code;
  }

  static void clear() {
    _code = null;
  }
}
