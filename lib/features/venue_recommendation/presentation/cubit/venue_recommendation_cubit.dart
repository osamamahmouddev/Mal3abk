import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/use_cases/submit_venue_recommendation_use_case.dart';
import 'venue_recommendation_state.dart';

class VenueRecommendationCubit extends Cubit<VenueRecommendationState>
    with SafeEmitCubitMixin<VenueRecommendationState> {
  VenueRecommendationCubit({required this.submitUseCase})
    : super(const VenueRecommendationState.initial());

  final SubmitVenueRecommendationUseCase submitUseCase;

  Future<bool> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) async {
    emitIfOpen(const VenueRecommendationState.submitting());
    final result = await submitUseCase(
      venueName: venueName,
      ownerName: ownerName,
      phoneNumber: phoneNumber,
      locationDescription: locationDescription,
      locationUrl: locationUrl,
    );
    if (result is Success<void>) {
      emitIfOpen(const VenueRecommendationState.success());
      return true;
    }
    final failure = (result as ApiFailure<void>).failure;
    emitIfOpen(VenueRecommendationState.error(failure.message));
    return false;
  }
}
