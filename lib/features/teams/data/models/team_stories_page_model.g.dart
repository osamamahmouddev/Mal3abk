// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_stories_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamStoriesPageModel _$TeamStoriesPageModelFromJson(
  Map<String, dynamic> json,
) => TeamStoriesPageModel(
  items: (json['items'] as List<dynamic>)
      .map((e) => TeamStoryModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalCount: (json['totalCount'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
);

Map<String, dynamic> _$TeamStoriesPageModelToJson(
  TeamStoriesPageModel instance,
) => <String, dynamic>{
  'items': instance.items,
  'totalCount': instance.totalCount,
  'page': instance.page,
  'pageSize': instance.pageSize,
};
