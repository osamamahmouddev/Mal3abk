// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'internal_game_invite_request_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InternalGameInviteRequestBody _$InternalGameInviteRequestBodyFromJson(
  Map<String, dynamic> json,
) => InternalGameInviteRequestBody(
  version: (json['version'] as num).toInt(),
  playerIds: (json['playerIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$InternalGameInviteRequestBodyToJson(
  InternalGameInviteRequestBody instance,
) => <String, dynamic>{
  'version': instance.version,
  'playerIds': instance.playerIds,
};
