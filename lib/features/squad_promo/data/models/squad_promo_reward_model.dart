/// A team whose squad discount the player can use on a booking now.
class SquadPromoRewardModel {
  const SquadPromoRewardModel({
    required this.teamId,
    required this.teamName,
    required this.discountPercent,
  });

  final String teamId;
  final String teamName;
  final int discountPercent;
}
