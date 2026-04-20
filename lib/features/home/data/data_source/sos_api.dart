import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/models/base_response.dart';
import 'package:retrofit/retrofit.dart';

part 'sos_api.g.dart';

@lazySingleton
@RestApi()
abstract class SosApi {
  @factoryMethod
  factory SosApi(Dio dio) = _SosApi;

  @MultiPart()
  @POST('/api/v1/shippers/transfers')
  Future<BaseResponse> createTransferRequest(
    @Part(name: "files") List<MultipartFile>? files,
  );
}
