import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/services/native_service.dart';

@singleton
class SoundEffect {
  late String _successScanning;
  late String _failedScanning;
  late String _clinkingCoins;
  late String _completed;

  @PostConstruct()
  void init() async {
    File f1 = await assetToFile("assets/sounds/success_scanning.mp3");
    File f2 = await assetToFile("assets/sounds/failed_scanning.mp3");
    File f3 = await assetToFile("assets/sounds/clinking_coins.mp3");
    File f4 = await assetToFile("assets/sounds/completed.mp3");

    _successScanning = f1.path;
    _failedScanning = f2.path;
    _clinkingCoins = f3.path;
    _completed = f4.path;
  }

  Future<File> assetToFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);

    final file = File(
      '${Directory.systemTemp.path}/${assetPath.split('/').last}',
    );

    await file.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
    );

    return file;
  }

  Future<void> playSuccessScanning() async {
    return NativeService.playSound(_successScanning);
  }

  Future<void> playFailedScanning() async {
    return NativeService.playSound(_failedScanning);
  }

  Future<void> playDeliveryCompleted() async {
    return NativeService.playSound(_clinkingCoins);
  }

  Future<void> playCompleted() async {
    return NativeService.playSound(_completed);
  }
}
