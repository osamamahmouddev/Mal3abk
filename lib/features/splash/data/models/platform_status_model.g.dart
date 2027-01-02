// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformStatusModel _$PlatformStatusModelFromJson(Map<String, dynamic> json) =>
    PlatformStatusModel(
      maintenance: json['maintenance'] as bool? ?? false,
      message: json['message'] as String?,
      enabledFeatures:
          (json['enabledFeatures'] as List<dynamic>?)?.cast<String>() ??
          const [],
      minSupportedVersion: json['minSupportedVersion'] as String? ?? '0.0.0',
    );

Map<String, dynamic> _$PlatformStatusModelToJson(
  PlatformStatusModel instance,
) => <String, dynamic>{
  'maintenance': instance.maintenance,
  'message': instance.message,
  'enabledFeatures': instance.enabledFeatures,
  'minSupportedVersion': instance.minSupportedVersion,
};
