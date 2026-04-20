import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/home/data/data_source/sos_api.dart';
import 'package:oneship_mobile/features/home/data/repository/sos_repository.dart';

@LazySingleton(as: SosRepository)
class SosRepositoryImpl extends SosRepository {
  final SosApi _api;

  SosRepositoryImpl(this._api);

  @override
  Future<Resource> createTransferRequest(List<File> files) {
    return request(
      () => _api.createTransferRequest(
        files.map((f) => MultipartFile.fromFileSync(f.path)).toList(),
      ),
    );
  }
}
