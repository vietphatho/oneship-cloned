import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_general_information_response.dart';
import 'package:oneship_mobile/features/home/data/models/response/shipper_rating_detail_response.dart';

abstract class GeneralInformationState {
  const GeneralInformationState();
}

class GeneralInformationInitialState extends GeneralInformationState {
  final Resource<ShipperGeneralInformationResponse> resource;

  const GeneralInformationInitialState(this.resource);
}

class GeneralInformationFetchRatingState extends GeneralInformationState {
  final Resource<ShipperRatingDetailResponse> resource;

  const GeneralInformationFetchRatingState(this.resource);
}
