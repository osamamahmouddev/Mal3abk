import 'package:json_annotation/json_annotation.dart';

part 'squad_promo_status_model.g.dart';

@JsonSerializable()
class SquadPromoStatusModel {
  const SquadPromoStatusModel({
    required this.status,
    required this.reasonCode,
    required this.featureEnabled,
    required this.isQualified,
    required this.canRedeem,
    required this.activeTeamMembers,
    required this.requiredTeamMembers,
    required this.attributedActiveMembers,
    required this.requiredAttributedMembers,
    required this.discountPercent,
    this.qualifiedAtUtc,
    this.consumedAtUtc,
  });

  final String status;
  final String reasonCode;
  final bool featureEnabled;
  final bool isQualified;
  final bool canRedeem;
  final int activeTeamMembers;
  final int requiredTeamMembers;
  final int attributedActiveMembers;
  final int requiredAttributedMembers;
  final int discountPercent;
  final DateTime? qualifiedAtUtc;
  final DateTime? consumedAtUtc;

  /// New players still help this team: its discount is not used yet.
  bool get canInvite =>
      featureEnabled &&
      const {'in_progress', 'issuing', 'available'}.contains(status);

  factory SquadPromoStatusModel.fromJson(Map<String, dynamic> json) =>
      _$SquadPromoStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$SquadPromoStatusModelToJson(this);
}
