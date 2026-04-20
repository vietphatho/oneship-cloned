import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/error_code.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';

import 'token_manager.dart';

class ApiInterceptor extends Interceptor {
  final TokenManager tokenManager;
  final Dio dio;

  Future<void>? _refreshFuture;

  ApiInterceptor(this.tokenManager, this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenManager.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_isTokenExpired(err)) {
      AppLogger().log(
        "request token expired",
        detail: err.requestOptions.uri.path,
      );

      final refreshToken = await tokenManager.getRefreshToken();
      if (refreshToken != null) {
        try {
          if (_refreshFuture != null) {
            await _refreshFuture;
          } else {
            _refreshFuture = _refreshToken(refreshToken);
            await _refreshFuture;
            _refreshFuture = null;
          }

          String? newAccessToken = await tokenManager.getAccessToken();
          // Gọi lại request ban đầu với token mới
          final retryRequest = err.requestOptions;
          retryRequest.headers['Authorization'] = 'Bearer $newAccessToken';
          final newResponse = await dio.fetch(retryRequest);

          AppLogger().log("retried response", detail: newResponse.data);
          return handler.resolve(newResponse);
        } catch (e) {
          if (e is DioException && e.response?.statusCode == 401) {
            AppLogger().log("retried failed", detail: e);
            await SecureStorage.deleteSecureData(KeyStorage.userId);
            await tokenManager.clearTokens();
            FunctionUtils.handleAfterLogOut();
            AppNavigator.globalKey.currentState!.pushReplacementNamed(
              PathRoutes.loginPage,
            );
          } else {
            AppLogger().log("another error refresh token", detail: e);
            return handler.next(e is DioException ? e : err);
          }
        }
      } else {
        AppLogger().log(
          "refresh token is null",
          detail: err.requestOptions.uri.path,
        );
        await SecureStorage.deleteSecureData(KeyStorage.userId);
        FunctionUtils.handleAfterLogOut();
        AppNavigator.globalKey.currentState!.pushReplacementNamed(
          PathRoutes.loginPage,
        );
      }
      return;
    }

    handler.next(err);
  }

  bool _isTokenExpired(DioException err) {
    return err.response?.statusCode == 401 &&
        [
          ErrorCodeEnum.auth005.key,
          ErrorCodeEnum.auth006.key,
          ErrorCodeEnum.auth007.key,
        ].contains(err.response?.data["errorCode"]);
  }

  Future<void> _refreshToken(String refreshToken) async {
    final refreshDio = Dio(
      BaseOptions(headers: {'refresh-token': refreshToken}),
    );
    final endpoint = dotenv.env[Constant.endpointKey] ?? "";
    final response = await refreshDio.post(
      '$endpoint${Constant.refreshTokenEndpoint}',
    );

    AppLogger().log("refresh token result", detail: response.data);

    await tokenManager.saveTokens(
      response.data['result']['access_token'],
      response.data['result']['refresh_token'],
    );
  }
}
