import 'package:json_annotation/json_annotation.dart';

part 'internal_game_participant_model.g.dart';

@JsonSerializable(explicitToJson: true)
class InternalGameParticipantModel {
  const InternalGameParticipantModel({
    required this.playerId,
    this.playerName = '',
    this.avatarUrl,
    this.isMe = false,
    this.attendance,
    this.side,
    this.positionIndex,
  });

  final String playerId;
  final String playerName;
  final String? avatarUrl;
  final bool isMe;
  final int? attendance;
  final int? side;
  final int? positionIndex;

  factory InternalGameParticipantModel.fromJson(Map<String, dynamic> json) =>
      _$InternalGameParticipantModelFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGameParticipantModelToJson(this);
}
