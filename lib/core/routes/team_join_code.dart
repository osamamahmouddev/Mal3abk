import 'invite_link.dart';
import 'squad_promo_deep_link.dart';

/// The codes the join screen accepts: a team's own code, or the campaign code
/// of a squad link.
class TeamJoinCode {
  const TeamJoinCode._();

  /// [raw] trimmed and upper-cased, or null when it has neither shape.
  static String? normalize(String? raw) =>
      InviteLink.normalize(raw) ?? SquadPromoDeepLink.normalize(raw);
}
