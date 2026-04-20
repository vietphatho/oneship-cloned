import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/storage/key_storage.dart';
import 'package:oneship_mobile/core/storage/secure_storage.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/data/data_source/home_api.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_availability_status_request.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_coordinates_request.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_general_information_response.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';
import 'package:oneship_mobile/features/home/data/repository/home_repository.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl extends HomeRepository {
  final HomeApi _api;
  String get _userId => getIt.get<UserManager>().currentUser?.id ?? "";

  HomeRepositoryImpl(this._api);
  @override
  Future<Resource> updateShipperCoordinates(LatLng coordinates) async {
    UpdateCoordinatesRequest requestBody = UpdateCoordinatesRequest.create(
      coordinates,
    );
    return request<dynamic, dynamic>(
      () => _api.updateShipperCoordinates(requestBody),
    );
  }

  @override
  Future<Resource> updateAvalabilityStatus(
    UpdateAvailabilityStatusRequest requestBody,
  ) {
    return request(() => _api.updateAvalabilityStatus(requestBody));
  }

  @override
  Future<Resource<ShipperGeneralInformationResponse>>
  getShipperGeneralInformation() {
    return request(() => _api.getShipperGeneralInformation(_userId));
  }

  @override
  Future<Resource<ShipperRatingDetailResponse>> getShipperRatingDetail() {
    return request(() => _api.getShipperRatingDetail(_userId));
  }

  @override
  Future<int> getTotalActiveTime() async {
    String? totalActiveTime = await SecureStorage.getSecureData(
      KeyStorage.totalDurationKey,
    );

    if (totalActiveTime != null && totalActiveTime.isNotEmpty) {
      return int.tryParse(totalActiveTime) ?? 0;
    } else {
      return 0;
    }
  }

  @override
  Future<double> getTotalDistance() async {
    String? totalDistance = await SecureStorage.getSecureData(
      KeyStorage.totalDistanceKey,
    );

    if (totalDistance != null && totalDistance.isNotEmpty) {
      return double.tryParse(totalDistance) ?? 0;
    } else {
      return 0;
    }
  }
}
