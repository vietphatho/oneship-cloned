import 'dart:io';

import 'package:oneship_mobile/core/base/base_repository.dart';
import 'package:oneship_mobile/core/base/resource.dart';

abstract class SosRepository extends BaseRepository {
  Future<Resource> createTransferRequest(List<File> files);
}
