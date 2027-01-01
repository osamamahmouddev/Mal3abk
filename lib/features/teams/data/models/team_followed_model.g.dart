// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_followed_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamFollowedModel _$TeamFollowedModelFromJson(Map<String, dynamic> json) =>
    TeamFollowedModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      city: json['city'] as String,
      matchesAgainst: (json['matchesAgainst'] as num).toInt(),
    );

Map<String, dynamic> _$TeamFollowedModelToJson(TeamFollowedModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logoUrl': instance.logoUrl,
      'city': instance.city,
      'matchesAgainst': instance.matchesAgainst,
    };
