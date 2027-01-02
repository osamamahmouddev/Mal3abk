import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/app_version_repo.dart';
import '../apis/platform_status_api_service.dart';

class AppVersionRepoImpl implements AppVersionRepo {
  const AppVersionRepoImpl({required this.api});

  final PlatformStatusApiService api;

  @override
  Future<ApiResult<String>> getMinimumSupportedVersion() async {
    try {
      return ApiResult.success((await api.getStatus()).minSupportedVersion);
    } catch (error, stackTrace) {
      return ApiResult.failure(ApiFailureMapper.map(error, stackTrace));
    }
  }
}
