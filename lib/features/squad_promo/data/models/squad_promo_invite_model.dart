import 'package:json_annotation/json_annotation.dart';

part 'squad_promo_invite_model.g.dart';

@JsonSerializable()
class SquadPromoInviteModel {
  const SquadPromoInviteModel({required this.inviteId, required this.code});

  final String inviteId;
  final String code;

  factory SquadPromoInviteModel.fromJson(Map<String, dynamic> json) =>
      _$SquadPromoInviteModelFromJson(json);

  Map<String, dynamic> toJson() => _$SquadPromoInviteModelToJson(this);
}
