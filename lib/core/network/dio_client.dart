// lib/core/network/dio_module.dart
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/network/api_logger.dart';

import 'api_interceptor.dart';
import 'token_manager.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio dio(TokenManager tokenManager) {
    String baseUrl = dotenv.env[Constant.endpointKey] ?? "";

    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: Constant.connectTimeout,
        receiveTimeout: Constant.receiveTimeout,
        sendTimeout: Constant.sendTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(ApiInterceptor(tokenManager, dio));
    dio.interceptors.add(ApiLogger());
    return dio;
  }

  @lazySingleton
  TokenManager tokenManager() => TokenManager();
}
