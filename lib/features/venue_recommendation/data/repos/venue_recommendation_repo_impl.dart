import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/venue_recommendation_repo.dart';
import '../apis/venue_recommendation_api_service.dart';

class VenueRecommendationRepoImpl implements VenueRecommendationRepo {
  VenueRecommendationRepoImpl(this._api);

  final VenueRecommendationApiService _api;

  @override
  Future<ApiResult<void>> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) async {
    try {
      await _api.submit(
        venueName: venueName,
        ownerName: ownerName,
        phoneNumber: phoneNumber,
        locationDescription: locationDescription,
        locationUrl: locationUrl,
      );
      return const ApiResult.success(null);
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }
}
