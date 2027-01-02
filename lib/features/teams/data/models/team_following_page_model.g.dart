// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_following_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamFollowingPageModel _$TeamFollowingPageModelFromJson(
  Map<String, dynamic> json,
) => TeamFollowingPageModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => TeamFollowedModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalCount: (json['totalCount'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
);

Map<String, dynamic> _$TeamFollowingPageModelToJson(
  TeamFollowingPageModel instance,
) => <String, dynamic>{
  'items': instance.items,
  'totalCount': instance.totalCount,
  'page': instance.page,
  'pageSize': instance.pageSize,
};
