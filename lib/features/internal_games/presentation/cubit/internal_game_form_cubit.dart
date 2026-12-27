import '../../../../core/network/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/internal_game_model.dart';
import '../../data/models/internal_game_preferences_model.dart';
import '../../domain/repos/internal_game_preferences_repo.dart';
import '../../domain/use_cases/save_internal_game_use_case.dart';
import 'internal_game_form_state.dart';

class InternalGameFormCubit extends Cubit<InternalGameFormState>
    with SafeEmitCubitMixin<InternalGameFormState> {
  InternalGameFormCubit({required this.save, this.preferencesRepo})
    : super(const InternalGameFormState.initial());
  final SaveInternalGameUseCase save;
  final InternalGamePreferencesRepo? preferencesRepo;

  Future<InternalGamePreferencesModel?> loadPreferences() async {
    final result = await preferencesRepo?.load();
    return switch (result) {
      Success(:final data) => data,
      _ => null,
    };
  }

  Future<void> submit({
    required String teamId,
    required String title,
    required String location,
    required DateTime? start,
    required DateTime? deadline,
    required int duration,
    required int size,
    InternalGameModel? original,
    bool pinStartTime = false,
  }) async {
    if (state is InternalGameFormLoading) return;
    emitIfOpen(const InternalGameFormState.loading());
    final result = await save(
      teamId: teamId,
      title: title,
      location: location,
      start: start,
      deadline: deadline,
      duration: duration,
      size: size,
      original: original,
      pinStartTime: pinStartTime,
    );
    if (isClosed) return;
    result.when(
      success: (game) => emitIfOpen(InternalGameFormState.success(game)),
      failure: (f) => emitIfOpen(InternalGameFormState.error(f.message)),
    );
  }
}
