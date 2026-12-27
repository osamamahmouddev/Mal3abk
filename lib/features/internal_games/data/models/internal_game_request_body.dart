import 'package:json_annotation/json_annotation.dart';

part 'internal_game_request_body.g.dart';

@JsonSerializable(explicitToJson: true)
class InternalGameRequestBody {
  const InternalGameRequestBody({
    required this.title,
    this.location,
    required this.startsAtUtc,
    required this.responseDeadlineUtc,
    required this.durationMinutes,
    required this.playersPerSide,
    this.version,
  });

  final String title;
  final String? location;
  final DateTime startsAtUtc;
  final DateTime responseDeadlineUtc;
  final int durationMinutes;
  final int playersPerSide;
  final int? version;

  factory InternalGameRequestBody.fromJson(Map<String, dynamic> json) =>
      _$InternalGameRequestBodyFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGameRequestBodyToJson(this);
}
