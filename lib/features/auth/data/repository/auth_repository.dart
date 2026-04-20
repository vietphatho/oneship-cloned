import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/auth/data/models/request/login_request.dart';
import 'package:oneship_mobile/features/auth/data/models/request/request_register_account.dart';
import 'package:oneship_mobile/features/auth/data/models/request/update_fcm_token_request.dart';
import 'package:oneship_mobile/features/auth/data/models/response/login_response.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';

abstract class AuthRepository extends BaseRepository {
  Future<Resource<LoginResponse>> login(LoginRequest body);

  Future<Resource> logout();

  Future<Resource> registerAccount(RequestRegisterAccount request);

  Future<Resource<OtpResult>> genOtpCode(String phoneNumber);

  Future<Resource> updateFcmToken(UpdateFcmTokenRequest requestBody);
}
