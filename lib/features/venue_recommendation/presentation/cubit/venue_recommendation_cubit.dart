import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/use_cases/submit_venue_recommendation_use_case.dart';

class VenueRecommendationState {
  const VenueRecommendationState({
    this.isSubmitting = false,
    this.isSubmitted = false,
    this.error,
  });

  final bool isSubmitting;
  final bool isSubmitted;
  final String? error;

  VenueRecommendationState copyWith({
    bool? isSubmitting,
    bool? isSubmitted,
    String? error,
    bool clearError = false,
  }) => VenueRecommendationState(
    isSubmitting: isSubmitting ?? this.isSubmitting,
    isSubmitted: isSubmitted ?? this.isSubmitted,
    error: clearError ? null : error ?? this.error,
  );
}

class VenueRecommendationCubit extends Cubit<VenueRecommendationState>
    with SafeEmitCubitMixin<VenueRecommendationState> {
  VenueRecommendationCubit(this._submit)
    : super(const VenueRecommendationState());

  final SubmitVenueRecommendationUseCase _submit;

  Future<bool> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) async {
    emitIfOpen(state.copyWith(isSubmitting: true, clearError: true));
    final result = await _submit(
      venueName: venueName,
      ownerName: ownerName,
      phoneNumber: phoneNumber,
      locationDescription: locationDescription,
      locationUrl: locationUrl,
    );
    return result.when(
      success: (_) {
        emitIfOpen(state.copyWith(isSubmitting: false, isSubmitted: true));
        return true;
      },
      failure: (failure) {
        emitIfOpen(state.copyWith(isSubmitting: false, error: failure.message));
        return false;
      },
    );
  }
}
