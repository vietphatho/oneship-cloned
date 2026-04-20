import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/change_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/create_second_password_request.dart';
import 'package:oneship_mobile/features/profile_management/data/models/request/verify_otp_request.dart';

abstract class ProfileManagementRepository extends BaseRepository {
  Future<Resource> changePassword(ChangePasswordRequest body);

  Future<Resource<OtpResult>> getOtpCode(String phoneNumber);

  Future<Resource> verifyOtp(VerifyOtpRequest body);

  Future<Resource> createSecondPassword(CreateSecondPasswordRequest body);

  Future<Resource<OtpResult>> sendOtpChangeSecondPw(String phoneNumber);

  Future<Resource> verifyOtpChangeSecondPw(VerifyOtpRequest body);

  Future<Resource> changeSecondPassword(ChangeSecondPasswordRequest body);
}
