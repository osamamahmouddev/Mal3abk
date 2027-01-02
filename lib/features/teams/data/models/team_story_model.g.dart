// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_story_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamStoryModel _$TeamStoryModelFromJson(Map<String, dynamic> json) =>
    TeamStoryModel(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      teamName: json['teamName'] as String,
      teamLogoUrl: json['teamLogoUrl'] as String?,
      mediaId: json['mediaId'] as String,
      mediaUrl: json['mediaUrl'] as String,
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String),
    );

Map<String, dynamic> _$TeamStoryModelToJson(TeamStoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teamId': instance.teamId,
      'teamName': instance.teamName,
      'teamLogoUrl': instance.teamLogoUrl,
      'mediaId': instance.mediaId,
      'mediaUrl': instance.mediaUrl,
      'createdAtUtc': instance.createdAtUtc.toIso8601String(),
      'expiresAtUtc': instance.expiresAtUtc.toIso8601String(),
    };
