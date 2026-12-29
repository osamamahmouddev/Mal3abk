import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/match_attendance_model.dart';
import '../../data/models/update_match_attendance_request_body.dart';
import '../../domain/repos/matches_repo.dart';

sealed class MatchAttendanceState {
  const MatchAttendanceState();
}

class MatchAttendanceInitial extends MatchAttendanceState {
  const MatchAttendanceInitial();
}

class MatchAttendanceLoading extends MatchAttendanceState {
  const MatchAttendanceLoading();
}

class MatchAttendanceSuccess extends MatchAttendanceState {
  const MatchAttendanceSuccess(this.summary, {this.isSaving = false});

  final MatchAttendanceSummaryModel summary;
  final bool isSaving;
}

class MatchAttendanceError extends MatchAttendanceState {
  const MatchAttendanceError(this.message);

  final String message;
}

class MatchAttendanceCubit extends Cubit<MatchAttendanceState>
    with SafeEmitCubitMixin<MatchAttendanceState> {
  MatchAttendanceCubit({required this.matchesRepo})
    : super(const MatchAttendanceInitial());

  final MatchesRepo matchesRepo;
  String? _matchId;

  Future<void> load(String matchId) async {
    _matchId = matchId;
    emitIfOpen(const MatchAttendanceLoading());
    final result = await matchesRepo.getMatchAttendance(matchId);
    result.when(
      success: (summary) => emitIfOpen(MatchAttendanceSuccess(summary)),
      failure: (failure) => emitIfOpen(MatchAttendanceError(failure.message)),
    );
  }

  Future<void> setStatus(int status) async {
    final matchId = _matchId;
    if (matchId == null || state is! MatchAttendanceSuccess) return;
    final current = (state as MatchAttendanceSuccess).summary;
    emitIfOpen(MatchAttendanceSuccess(current, isSaving: true));
    final result = await matchesRepo.updateMatchAttendance(
      matchId,
      UpdateMatchAttendanceRequestBody(status),
    );
    result.when(
      success: (summary) => emitIfOpen(MatchAttendanceSuccess(summary)),
      failure: (failure) => emitIfOpen(MatchAttendanceSuccess(current)),
    );
  }
}
