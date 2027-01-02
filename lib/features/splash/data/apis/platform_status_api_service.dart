import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_constants.dart';
import '../models/platform_status_model.dart';

part 'platform_status_api_service.g.dart';

@RestApi()
abstract class PlatformStatusApiService {
  factory PlatformStatusApiService(Dio dio, {String? baseUrl}) =
      _PlatformStatusApiService;

  @GET(ApiConstants.platformStatus)
  Future<PlatformStatusModel> getStatus();
}
