import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';

class VenueRecommendationApiService {
  VenueRecommendationApiService(this._dio);

  final Dio _dio;

  Future<void> submit({
    required String venueName,
    String? ownerName,
    required String phoneNumber,
    String? locationDescription,
    String? locationUrl,
  }) async {
    await _dio.post<void>(
      ApiConstants.venueRecommendations,
      data: {
        'venueName': venueName,
        'ownerName': ownerName,
        'phoneNumber': phoneNumber,
        'locationDescription': locationDescription,
        'locationUrl': locationUrl,
      },
    );
  }
}
