import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';
import 'package:oneship_mobile/features/user/data/models/response/check_document_result.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';

@lazySingleton
class UserManager {
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  CheckDocumentResult? _documentResult;
  CheckDocumentResult? get documentResult => _documentResult;

  ShipperRatingDetailResponse? _ratingDetail;
  ShipperRatingDetailResponse? get ratingDetail => _ratingDetail;

  void setUser(UserModel user) {
    _currentUser = user;
  }

  void setRatingDetail(ShipperRatingDetailResponse ratingDetail) {
    _ratingDetail = ratingDetail;
  }

  void setDocumenResult(CheckDocumentResult result) {
    _documentResult = result;
  }

  void clearUser() {
    _currentUser = null;
    _documentResult = null;
  }

  bool get isLoggedIn => _currentUser != null;
}
