import 'package:json_annotation/json_annotation.dart';

import 'team_followed_model.dart';

part 'team_following_page_model.g.dart';

@JsonSerializable()
class TeamFollowingPageModel {
  const TeamFollowingPageModel({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<TeamFollowedModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory TeamFollowingPageModel.fromJson(Map<String, dynamic> json) =>
      _$TeamFollowingPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeamFollowingPageModelToJson(this);
}
