import 'package:json_annotation/json_annotation.dart';

import 'team_story_model.dart';

part 'team_stories_page_model.g.dart';

@JsonSerializable()
class TeamStoriesPageModel {
  const TeamStoriesPageModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<TeamStoryModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory TeamStoriesPageModel.fromJson(Map<String, dynamic> json) =>
      _$TeamStoriesPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeamStoriesPageModelToJson(this);
}
