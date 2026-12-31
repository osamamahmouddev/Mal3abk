import '../../../../core/network/api_result.dart';

abstract class VenueRecommendationRepo {
  Future<ApiResult<void>> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  });
}
