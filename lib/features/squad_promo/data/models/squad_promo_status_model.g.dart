// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'squad_promo_status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SquadPromoStatusModel _$SquadPromoStatusModelFromJson(
  Map<String, dynamic> json,
) => SquadPromoStatusModel(
  status: json['status'] as String,
  reasonCode: json['reasonCode'] as String,
  featureEnabled: json['featureEnabled'] as bool,
  isQualified: json['isQualified'] as bool,
  canRedeem: json['canRedeem'] as bool,
  activeTeamMembers: (json['activeTeamMembers'] as num).toInt(),
  requiredTeamMembers: (json['requiredTeamMembers'] as num).toInt(),
  attributedActiveMembers: (json['attributedActiveMembers'] as num).toInt(),
  requiredAttributedMembers: (json['requiredAttributedMembers'] as num).toInt(),
  discountPercent: (json['discountPercent'] as num).toInt(),
  qualifiedAtUtc: json['qualifiedAtUtc'] == null
      ? null
      : DateTime.parse(json['qualifiedAtUtc'] as String),
  consumedAtUtc: json['consumedAtUtc'] == null
      ? null
      : DateTime.parse(json['consumedAtUtc'] as String),
);

Map<String, dynamic> _$SquadPromoStatusModelToJson(
  SquadPromoStatusModel instance,
) => <String, dynamic>{
  'status': instance.status,
  'reasonCode': instance.reasonCode,
  'featureEnabled': instance.featureEnabled,
  'isQualified': instance.isQualified,
  'canRedeem': instance.canRedeem,
  'activeTeamMembers': instance.activeTeamMembers,
  'requiredTeamMembers': instance.requiredTeamMembers,
  'attributedActiveMembers': instance.attributedActiveMembers,
  'requiredAttributedMembers': instance.requiredAttributedMembers,
  'discountPercent': instance.discountPercent,
  'qualifiedAtUtc': instance.qualifiedAtUtc?.toIso8601String(),
  'consumedAtUtc': instance.consumedAtUtc?.toIso8601String(),
};
