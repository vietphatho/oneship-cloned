import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/data_source/user_api.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_bank_account.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_registration.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_relative.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/data/models/response/get_user_documents_response.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';
import 'package:oneship_mobile/features/user/data/repository/user_repository.dart';

@LazySingleton(as: UserRepository)
class UserRepositoryImpl extends UserRepository {
  final UserApi _userApi;

  UserRepositoryImpl(this._userApi);

  String get _userId => getIt.get<UserManager>().currentUser?.id ?? "";

  @override
  Future<Resource> addUserDocument(
    String id,
    RequestUserRegistration requestUser,
  ) async {
    final multipartFile = requestUser.files!.map((path) => File(path)).toList();
    final response = _userApi.addUserDocument(
      id,
      true,
      requestUser.ownerType,
      requestUser.documentType!,
      requestUser.documentNumber,
      requestUser.dateOfIssue,
      requestUser.expirationDate,
      requestUser.placeOfIssue,
      requestUser.fullName,
      requestUser.dateOfBirth,
      requestUser.documentClass,
      requestUser.gender,
      multipartFile,
    );
    return request(() => response);
  }

  @override
  Future<Resource> createUserRelative(
    String id,
    RequestUserRelative requestUser,
  ) async {
    return request<dynamic, dynamic>(
      () => _userApi.createUserRelative(id, true, requestUser.toJson()),
    );
  }

  @override
  Future<Resource> addBankAccount(String id, RequestBankAccount requestUser) {
    return request<dynamic, dynamic>(
      () => _userApi.addBankAccount(id, true, requestUser.toJson()),
    );
  }

  @override
  Future<Resource<UserModel>> updateUserAvatar(
    String id,
    String filePath,
  ) async {
    final avatar = File(filePath);

    return request(() => _userApi.updateUserAvatar(id, avatar));
  }

  @override
  Future<Resource<UserModel>> getUserInfo() {
    return request(() => _userApi.getUserInfo());
  }

  @override
  Future<Resource<CheckDocumentResult>> checkDocument(String id) {
    return request(() => _userApi.checkDocument(id));
  }

  @override
  Future<Resource<GetUserDocumentsResponse>> getUserDocuments({
    required String documentType,
  }) {
    return request(
      () => _userApi.getDocuments(_userId, documentType: documentType),
    );
  }

  @override
  Future<Resource> updateUserDocument(
    String id,
    String documentId,
    RequestUserRegistration requestUser,
  ) {
    final multipartFile = requestUser.files!.map((path) => File(path)).toList();
    final response = _userApi.updateUserDocument(
      id,
      documentId,
      requestUser.ownerType,
      requestUser.documentType!,
      requestUser.documentNumber,
      requestUser.dateOfIssue,
      requestUser.expirationDate,
      requestUser.placeOfIssue,
      requestUser.fullName,
      requestUser.dateOfBirth,
      requestUser.documentClass,
      requestUser.gender,
      multipartFile,
    );
    return request(() => response);
  }
}
