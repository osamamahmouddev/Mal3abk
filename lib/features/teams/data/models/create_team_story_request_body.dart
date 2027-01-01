import 'package:json_annotation/json_annotation.dart';

part 'create_team_story_request_body.g.dart';

@JsonSerializable()
class CreateTeamStoryRequestBody {
  const CreateTeamStoryRequestBody({required this.mediaId});

  final String mediaId;

  factory CreateTeamStoryRequestBody.fromJson(Map<String, dynamic> json) =>
      _$CreateTeamStoryRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTeamStoryRequestBodyToJson(this);
}
