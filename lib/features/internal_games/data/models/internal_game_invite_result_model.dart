import 'package:json_annotation/json_annotation.dart';

part 'internal_game_invite_result_model.g.dart';

@JsonSerializable()
class InternalGameInviteResultModel {
  const InternalGameInviteResultModel({required this.invitedCount});

  final int invitedCount;

  factory InternalGameInviteResultModel.fromJson(Map<String, dynamic> json) =>
      _$InternalGameInviteResultModelFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGameInviteResultModelToJson(this);
}
