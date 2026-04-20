import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_bank_account.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_registration.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_relative.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/data/models/response/get_user_documents_response.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';

abstract class UserRepository extends BaseRepository {
  Future<Resource> addUserDocument(
    String id,
    RequestUserRegistration requestUser,
  );

  Future<Resource> updateUserDocument(
    String id,
    String documentId,
    RequestUserRegistration requestUser,
  );
  Future<Resource<GetUserDocumentsResponse>> getUserDocuments({
    required String documentType,
  });

  Future<Resource> createUserRelative(
    String id,
    RequestUserRelative requestUser,
  );

  Future<Resource> addBankAccount(String id, RequestBankAccount requestUser);

  Future<Resource<UserModel>> updateUserAvatar(String id, String filePath);

  Future<Resource<UserModel>> getUserInfo();

  Future<Resource<CheckDocumentResult>> checkDocument(String id);
}
