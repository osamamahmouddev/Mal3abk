import 'internal_game_model.dart';

class InternalGameFormRouteModel {
  const InternalGameFormRouteModel({required this.teamId, this.game});
  final String teamId;
  final InternalGameModel? game;
}
