import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/data/models/response/get_user_documents_response.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'user_api.g.dart';

@lazySingleton
@RestApi()
abstract class UserApi {
  @factoryMethod
  factory UserApi(Dio dio) = _UserApi;

  @POST("/api/v1/users/{id}/documents")
  @MultiPart()
  Future<BaseResponse<dynamic, dynamic>> addUserDocument(
    @Path("id") String id,
    @Path('checkDocuments') bool checkDocuments,
    @Part(name: "ownerType") String ownerType,
    @Part(name: "documentType") String documentType,
    @Part(name: "documentNumber") String? documentNumber,
    @Part(name: "dateOfIssue") String? dateOfIssue,
    @Part(name: "expirationDate") String? expirationDate,
    @Part(name: "placeOfIssue") String? placeOfIssue,
    @Part(name: "fullName") String? fullName,
    @Part(name: "dateOfBirth") String? dateOfBirth,
    @Part(name: "documentClass") String? documentClass,
    @Part(name: "gender") String? gender,
    @Part(name: "files") List<File> files,
  );

  @GET("/api/v1/users/{id}/documents")
  Future<BaseResponse<GetUserDocumentsResponse, BaseError>> getDocuments(
    @Path("id") String userId, {
    @Query("documentType") required String documentType,
  });

  @POST("/api/v1/users/{id}/relative")
  Future<BaseResponse<dynamic, dynamic>> createUserRelative(
    @Path('id') String id,
    @Path('checkDocuments') bool checkDocuments,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/v1/users/{id}/payment-cards")
  Future<BaseResponse<dynamic, dynamic>> addBankAccount(
    @Path("id") String id,
    @Path('checkDocuments') bool checkDocuments,
    @Body() Map<String, dynamic> body,
  );

  @MultiPart()
  @PATCH("/api/v1/users/{id}/avatar")
  Future<BaseResponse<UserModel, BaseError>> updateUserAvatar(
    @Path("id") String id,
    @Part() File avatar,
  );

  @GET("/api/v1/auth/me")
  Future<BaseResponse<UserModel, BaseError>> getUserInfo();

  @GET("/api/v1/shippers/{userId}/check-documents")
  Future<BaseResponse<CheckDocumentResult, BaseError>> checkDocument(
    @Path("userId") String id,
  );

  @PATCH("/api/v1/user/{id}/documents/{documentId}")
  Future<BaseResponse<dynamic, dynamic>> updateUserDocument(
    @Path("id") String id,
    @Path("documentId") String documentId,
    @Part(name: "ownerType") String ownerType,
    @Part(name: "documentType") String documentType,
    @Part(name: "documentNumber") String? documentNumber,
    @Part(name: "dateOfIssue") String? dateOfIssue,
    @Part(name: "expirationDate") String? expirationDate,
    @Part(name: "placeOfIssue") String? placeOfIssue,
    @Part(name: "fullName") String? fullName,
    @Part(name: "dateOfBirth") String? dateOfBirth,
    @Part(name: "documentClass") String? documentClass,
    @Part(name: "gender") String? gender,
    @Part(name: "files") List<File> files,
  );
}
