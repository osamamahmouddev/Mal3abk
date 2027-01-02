import 'package:json_annotation/json_annotation.dart';

part 'team_followed_model.g.dart';

@JsonSerializable()
class TeamFollowedModel {
  const TeamFollowedModel({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.city,
    required this.matchesAgainst,
  });

  final String id;
  final String name;
  final String? logoUrl;
  final String city;
  final int matchesAgainst;

  factory TeamFollowedModel.fromJson(Map<String, dynamic> json) =>
      _$TeamFollowedModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeamFollowedModelToJson(this);
}
