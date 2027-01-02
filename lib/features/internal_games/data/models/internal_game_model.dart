import 'package:json_annotation/json_annotation.dart';
import 'internal_game_participant_model.dart';

part 'internal_game_model.g.dart';

@JsonSerializable(explicitToJson: true)
class InternalGameModel {
  const InternalGameModel({
    required this.id,
    required this.teamId,
    required this.title,
    this.location,
    required this.startsAtUtc,
    required this.responseDeadlineUtc,
    required this.durationMinutes,
    required this.playersPerSide,
    required this.status,
    required this.version,
    this.cancellationReason,
    this.canManage = false,
    this.canRespond = false,
    this.canFinalize = false,
    this.participants = const [],
  });

  final String id;
  final String teamId;
  final String title;
  final String? location;
  final DateTime startsAtUtc;
  final DateTime responseDeadlineUtc;
  final int durationMinutes;
  final int playersPerSide;
  final int status;
  final int version;
  final String? cancellationReason;
  final bool canManage;
  final bool canRespond;
  final bool canFinalize;
  final List<InternalGameParticipantModel> participants;

  factory InternalGameModel.fromJson(Map<String, dynamic> json) =>
      _$InternalGameModelFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGameModelToJson(this);
}
