// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'internal_game_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InternalGamePageModel _$InternalGamePageModelFromJson(
  Map<String, dynamic> json,
) => InternalGamePageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => InternalGameModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
  page: (json['page'] as num?)?.toInt() ?? 1,
  pageSize: (json['pageSize'] as num?)?.toInt() ?? 20,
);

Map<String, dynamic> _$InternalGamePageModelToJson(
  InternalGamePageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'totalCount': instance.totalCount,
  'page': instance.page,
  'pageSize': instance.pageSize,
};
