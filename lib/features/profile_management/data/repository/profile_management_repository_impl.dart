import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/profile_management/data/data_sources/profile_management_api.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/create_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/get_otp_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/verify_otp_request.dart';
import 'package:oneship_mobile/features/profile_management/data/repository/profile_management_repository.dart';

@LazySingleton(as: ProfileManagementRepository)
class ProfileManagementRepositoryImpl extends ProfileManagementRepository {
  final ProfileManagementApi _api;

  ProfileManagementRepositoryImpl(this._api);

  @override
  Future<Resource<OtpResult>> getOtpCode(String phoneNumber) {
    return request(
      () => _api.genOtpCode(GetOtpRequest(phone: phoneNumber)),
      errorParsing: OtpError.fromJson,
    );
  }

  @override
  Future<Resource> changePassword(ChangePasswordRequest body) {
    return request(() => _api.changePassword(body));
  }

  @override
  Future<Resource> verifyOtp(VerifyOtpRequest body) {
    return request(() => _api.verifyOtp(body));
  }

  @override
  Future<Resource> createSecondPassword(CreateSecondPasswordRequest body) {
    return request(() => _api.createSecondPassword(body));
  }

  @override
  Future<Resource> changeSecondPassword(ChangeSecondPasswordRequest body) {
    return request(() => _api.changeSecondPassword(body));
  }

  @override
  Future<Resource<OtpResult>> sendOtpChangeSecondPw(String phoneNumber) {
    return request(() => _api.sendOtpChangeSecondPw(GetOtpRequest(phone: phoneNumber)));
  }

  @override
  Future<Resource> verifyOtpChangeSecondPw(VerifyOtpRequest body) {
    return request(() => _api.verifyOtpChangeSecondPw(body));
  }
}
