import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/utils/logger.dart';
import 'package:oneship_mobile/features/auth/data/data_sources/auth_api.dart';
import 'package:oneship_mobile/features/auth/data/models/request/login_request.dart';
import 'package:oneship_mobile/features/auth/data/models/request/request_register_account.dart';
import 'package:oneship_mobile/features/auth/data/models/request/update_fcm_token_request.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_error_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/auth/data/repository/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl extends AuthRepository {
  final AuthApi _authApi;

  AuthRepositoryImpl(this._authApi);

  @override
  Future<Resource<LoginResponse>> login(LoginRequest body) async {
    return request<LoginResponse, LoginErrorResponse>(
      () => _authApi.login(body),
      errorParsing: LoginErrorResponse.fromJson,
    );
  }

  @override
  Future<Resource> logout() {
    return request<dynamic, BaseError>(() => _authApi.logout());
  }

  @override
  Future<Resource> registerAccount(RequestRegisterAccount requestJson) async {
    logger.e(requestJson.toJson());
    return request<void, BaseError>(
      () => _authApi.registerAccount(requestJson),
    );
  }

  @override
  Future<Resource<OtpResult>> genOtpCode(String phoneNumber) async {
    return request<OtpResult, OtpError>(
      () => _authApi.genOtpCode({"phone": phoneNumber}),
      errorParsing: (errorJson) => OtpError.fromJson(errorJson),
    );
  }

  @override
  Future<Resource> updateFcmToken(UpdateFcmTokenRequest requestBody) {
    return request(() => _authApi.updateFcmToken(requestBody));
  }
}
