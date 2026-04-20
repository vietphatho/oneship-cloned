import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/splash/data/datasources/system_api.dart';
import 'package:oneship_mobile/features/splash/data/models/get_system_config_response.dart';
import 'package:oneship_mobile/features/splash/data/repositories/system_repository.dart';
import 'package:path_provider/path_provider.dart';

@LazySingleton(as: SystemRepository)
class SystemRepositoryImpl extends SystemRepository {
  final SystemApi _api;

  SystemRepositoryImpl(this._api);

  @override
  Future<Resource<GetSystemConfigResponse>> getSystemConfig() {
    return request(() => _api.getSystemConfig());
  }

  @override
  Future<String> downloadAndSaveLogo(String url) async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/logo.png';

    await Dio().download(url, filePath);

    return filePath;
  }

  @override
  Future<String?> loadLocalLogo() async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/logo.png';

    bool exists = await File(filePath).exists();

    if (exists) return filePath;
    return null;
  }
}
