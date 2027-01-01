import 'package:json_annotation/json_annotation.dart';

part 'team_story_model.g.dart';

@JsonSerializable()
class TeamStoryModel {
  const TeamStoryModel({
    required this.id,
    required this.teamId,
    required this.teamName,
    this.teamLogoUrl,
    required this.mediaId,
    required this.mediaUrl,
    required this.createdAtUtc,
    required this.expiresAtUtc,
  });

  final String id;
  final String teamId;
  final String teamName;
  final String? teamLogoUrl;
  final String mediaId;
  final String mediaUrl;
  final DateTime createdAtUtc;
  final DateTime expiresAtUtc;

  factory TeamStoryModel.fromJson(Map<String, dynamic> json) =>
      _$TeamStoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeamStoryModelToJson(this);
}
