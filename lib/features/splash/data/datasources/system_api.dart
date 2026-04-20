import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/splash/data/models/get_system_config_response.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'system_api.g.dart';

@lazySingleton
@RestApi()
abstract class SystemApi {
  @factoryMethod
  factory SystemApi(Dio dio) = _SystemApi;

  @GET("/api/v1/system/options/company-config")
  Future<BaseResponse<GetSystemConfigResponse, BaseError>> getSystemConfig();
}
