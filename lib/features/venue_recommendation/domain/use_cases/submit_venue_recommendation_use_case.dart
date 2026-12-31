import '../../../../core/network/api_result.dart';
import '../repos/venue_recommendation_repo.dart';

class SubmitVenueRecommendationUseCase {
  SubmitVenueRecommendationUseCase(this._repo);

  final VenueRecommendationRepo _repo;

  Future<ApiResult<void>> call({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) => _repo.submit(
    venueName: venueName,
    ownerName: ownerName,
    phoneNumber: phoneNumber,
    locationDescription: locationDescription,
    locationUrl: locationUrl,
  );
}
