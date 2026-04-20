import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_error.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_availability_status_request.dart';
import 'package:oneship_mobile/features/home/data/models/request/update_coordinates_request.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_general_information_response.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';
import 'package:retrofit/retrofit.dart';

part 'home_api.g.dart';

@lazySingleton
@RestApi()
abstract class HomeApi {
  @factoryMethod
  factory HomeApi(Dio dio) = _HomeApi;

  @PATCH("/api/v1/users/coordinates")
  Future<BaseResponse<dynamic, dynamic>> updateShipperCoordinates(
    @Body() UpdateCoordinatesRequest requestBody,
  );

  @PATCH("/api/v1/users/availability")
  Future<BaseResponse> updateAvalabilityStatus(
    @Body() UpdateAvailabilityStatusRequest requestBody,
  );

  @GET("/api/v1/statistics/users/{userId}/shipping-summary")
  Future<BaseResponse<ShipperGeneralInformationResponse, BaseError>>
  getShipperGeneralInformation(@Path("userId") String userId);

  @GET("/api/v1/reviews/users/{userId}/stats")
  Future<BaseResponse<ShipperRatingDetailResponse, BaseError>>
  getShipperRatingDetail(@Path("userId") String userId);
}
