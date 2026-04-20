import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/splash/data/models/get_system_config_response.dart';

abstract class SystemRepository extends BaseRepository {
  Future<Resource<GetSystemConfigResponse>> getSystemConfig();

  Future<String?> loadLocalLogo();

  Future<String> downloadAndSaveLogo(String url);
}
