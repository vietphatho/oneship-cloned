import 'package:dio/dio.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/logger.dart';

class ApiLogger extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.f('➡️ [REQUEST] ${options.method} ${options.uri}');
    AppLogger().log(
      "REQUEST API",
      detail:
          "url: ${options.uri}; "
          "data: ${options.data}",
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger.d(
      '✅ [RESPONSE] ${response.statusCode} ${response.requestOptions.uri}',
    );
    AppLogger().log(
      "RESPONSE API",
      detail:
          "${response.statusCode}; "
          "url: ${response.requestOptions.uri}; "
          "data: ${response.data}",
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.e('❌ [ERROR] ${err.type} ${err.message} ');
    AppLogger().log("ERROR API", detail: "${err.type} ${err.message} ");
    super.onError(err, handler);
  }
}
