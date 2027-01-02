// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'internal_game_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InternalGameModel _$InternalGameModelFromJson(Map<String, dynamic> json) =>
    InternalGameModel(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      title: json['title'] as String,
      location: json['location'] as String?,
      startsAtUtc: DateTime.parse(json['startsAtUtc'] as String),
      responseDeadlineUtc: DateTime.parse(
        json['responseDeadlineUtc'] as String,
      ),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      playersPerSide: (json['playersPerSide'] as num).toInt(),
      status: (json['status'] as num).toInt(),
      version: (json['version'] as num).toInt(),
      cancellationReason: json['cancellationReason'] as String?,
      canManage: json['canManage'] as bool? ?? false,
      canRespond: json['canRespond'] as bool? ?? false,
      canFinalize: json['canFinalize'] as bool? ?? false,
      participants:
          (json['participants'] as List<dynamic>?)
              ?.map(
                (e) => InternalGameParticipantModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$InternalGameModelToJson(InternalGameModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teamId': instance.teamId,
      'title': instance.title,
      'location': instance.location,
      'startsAtUtc': instance.startsAtUtc.toIso8601String(),
      'responseDeadlineUtc': instance.responseDeadlineUtc.toIso8601String(),
      'durationMinutes': instance.durationMinutes,
      'playersPerSide': instance.playersPerSide,
      'status': instance.status,
      'version': instance.version,
      'cancellationReason': instance.cancellationReason,
      'canManage': instance.canManage,
      'canRespond': instance.canRespond,
      'canFinalize': instance.canFinalize,
      'participants': instance.participants.map((e) => e.toJson()).toList(),
    };
