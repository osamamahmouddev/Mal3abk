import 'package:json_annotation/json_annotation.dart';

part 'internal_game_invite_request_body.g.dart';

@JsonSerializable(explicitToJson: true)
class InternalGameInviteRequestBody {
  const InternalGameInviteRequestBody({
    required this.version,
    required this.playerIds,
  });

  final int version;
  final List<String> playerIds;

  factory InternalGameInviteRequestBody.fromJson(Map<String, dynamic> json) =>
      _$InternalGameInviteRequestBodyFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGameInviteRequestBodyToJson(this);
}
