import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/internal_game_model.dart';
part 'internal_game_details_state.freezed.dart';

@freezed
sealed class InternalGameDetailsState with _$InternalGameDetailsState {
  const factory InternalGameDetailsState.initial() = InternalGameDetailsInitial;
  const factory InternalGameDetailsState.loading() = InternalGameDetailsLoading;
  const factory InternalGameDetailsState.success(
    InternalGameModel game, {
    @Default(false) bool busy,
    String? message,
  }) = InternalGameDetailsSuccess;
  const factory InternalGameDetailsState.error(String message) =
      InternalGameDetailsError;
}
