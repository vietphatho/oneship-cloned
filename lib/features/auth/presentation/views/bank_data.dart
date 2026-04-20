import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/features/payment/data/models/vietnam_bank_model.dart';

@singleton
class BankData {
  static List<VietnamBankModel> _vietnamBanks = [];
  static List<VietnamBankModel> get vietnamBanks => _vietnamBanks;

  @PostConstruct()
  Future<void> init() async {
    final String banksResponse = await rootBundle.loadString(
      'assets/json/vietnam_banks.json',
    );
    var rawData = jsonDecode(banksResponse)["data"] as List;

    _vietnamBanks = rawData.map((e) => VietnamBankModel.fromJson(e)).toList();
  }
}
