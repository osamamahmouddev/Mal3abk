import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_constants.dart';
import '../models/venue_recommendation_request_body.dart';

part 'venue_recommendation_api_service.g.dart';

@RestApi()
abstract class VenueRecommendationApiService {
  factory VenueRecommendationApiService(Dio dio, {String? baseUrl}) =
      _VenueRecommendationApiService;

  @POST(ApiConstants.venueRecommendations)
  Future<void> submit(@Body() VenueRecommendationRequestBody body);
}
