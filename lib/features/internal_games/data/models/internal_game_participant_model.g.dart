// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'internal_game_participant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InternalGameParticipantModel _$InternalGameParticipantModelFromJson(
  Map<String, dynamic> json,
) => InternalGameParticipantModel(
  playerId: json['playerId'] as String,
  playerName: json['playerName'] as String? ?? '',
  avatarUrl: json['avatarUrl'] as String?,
  isMe: json['isMe'] as bool? ?? false,
  attendance: (json['attendance'] as num?)?.toInt(),
  side: (json['side'] as num?)?.toInt(),
  positionIndex: (json['positionIndex'] as num?)?.toInt(),
);

Map<String, dynamic> _$InternalGameParticipantModelToJson(
  InternalGameParticipantModel instance,
) => <String, dynamic>{
  'playerId': instance.playerId,
  'playerName': instance.playerName,
  'avatarUrl': instance.avatarUrl,
  'isMe': instance.isMe,
  'attendance': instance.attendance,
  'side': instance.side,
  'positionIndex': instance.positionIndex,
};
