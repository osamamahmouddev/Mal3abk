import '../../../../core/network/api_result.dart';

abstract class AppVersionRepo {
  Future<ApiResult<String>> getMinimumSupportedVersion();
}
