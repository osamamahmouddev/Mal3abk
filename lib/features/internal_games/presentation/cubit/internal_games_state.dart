import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/internal_game_page_model.dart';
part 'internal_games_state.freezed.dart';

@freezed
sealed class InternalGamesState with _$InternalGamesState {
  const factory InternalGamesState.initial() = InternalGamesInitial;
  const factory InternalGamesState.loading() = InternalGamesLoading;
  const factory InternalGamesState.success(InternalGamePageModel data) =
      InternalGamesSuccess;
  const factory InternalGamesState.error(String message) = InternalGamesError;
}
