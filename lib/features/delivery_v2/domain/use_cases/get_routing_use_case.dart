import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/delivery_v2/data/models/request/get_routing_request.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/entities/route_path_entity.dart';
import 'package:oneship_mobile/features/delivery_v2/domain/repositories/delivery_repository.dart';

@lazySingleton
class GetRoutingUseCase {
  final DeliveryRepository _repository;

  GetRoutingUseCase(this._repository);

  Future<Resource<RoutePathEntity>> call(GetRoutingRequest request) {
    return _repository.getRouting(request);
  }
}
