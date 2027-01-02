import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/internal_game_model.dart';
part 'internal_game_form_state.freezed.dart';

@freezed
sealed class InternalGameFormState with _$InternalGameFormState {
  const factory InternalGameFormState.initial() = InternalGameFormInitial;
  const factory InternalGameFormState.loading() = InternalGameFormLoading;
  const factory InternalGameFormState.success(InternalGameModel game) =
      InternalGameFormSuccess;
  const factory InternalGameFormState.error(String message) =
      InternalGameFormError;
}
