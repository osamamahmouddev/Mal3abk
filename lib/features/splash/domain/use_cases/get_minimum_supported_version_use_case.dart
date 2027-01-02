import '../../../../core/network/api_result.dart';
import '../repos/app_version_repo.dart';

class GetMinimumSupportedVersionUseCase {
  const GetMinimumSupportedVersionUseCase({required this.repo});

  final AppVersionRepo repo;

  Future<ApiResult<String>> call() => repo.getMinimumSupportedVersion();
}
