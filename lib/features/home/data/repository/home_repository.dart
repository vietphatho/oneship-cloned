import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_availability_status_request.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_general_information_response.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

abstract class HomeRepository extends BaseRepository {
  Future<Resource> updateShipperCoordinates(LatLng coordinates);

  Future<Resource> updateAvalabilityStatus(
    UpdateAvailabilityStatusRequest requestBody,
  );

  Future<Resource<ShipperGeneralInformationResponse>>
  getShipperGeneralInformation();

  Future<Resource<ShipperRatingDetailResponse>> getShipperRatingDetail();

  Future<double> getTotalDistance();

  Future<int> getTotalActiveTime();
}
