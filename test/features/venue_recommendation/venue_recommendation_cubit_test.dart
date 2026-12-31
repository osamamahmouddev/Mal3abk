import 'package:flutter_test/flutter_test.dart';

import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/venue_recommendation/domain/repos/venue_recommendation_repo.dart';
import 'package:mal3abk/features/venue_recommendation/domain/use_cases/submit_venue_recommendation_use_case.dart';
import 'package:mal3abk/features/venue_recommendation/presentation/cubit/venue_recommendation_cubit.dart';

void main() {
  test('submits a recommendation and exposes success state', () async {
    final repo = _FakeVenueRecommendationRepo();
    final cubit = VenueRecommendationCubit(
      submitUseCase: SubmitVenueRecommendationUseCase(repo: repo),
    );
    addTearDown(cubit.close);

    final submitted = await cubit.submit(
      venueName: 'Test pitch',
      phoneNumber: '+201000000000',
      locationUrl: 'https://maps.google.com/?q=test',
    );

    expect(submitted, isTrue);
    expect(cubit.state.isSubmitted, isTrue);
    expect(repo.lastVenueName, 'Test pitch');
  });
}

class _FakeVenueRecommendationRepo implements VenueRecommendationRepo {
  String? lastVenueName;

  @override
  Future<ApiResult<void>> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) async {
    lastVenueName = venueName;
    return const ApiResult.success(null);
  }
}
