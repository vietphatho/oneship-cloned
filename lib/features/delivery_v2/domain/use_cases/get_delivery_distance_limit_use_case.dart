import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

@lazySingleton
class GetDeliveryDistanceLimitUseCase {
  double call(String fullAddress) {
    if (fullAddress.isEmpty) return double.maxFinite;
    final normalized = fullAddress.trim();

    const specificPatterns = [
      r'^\d+',
      r'^(Số|Chung\s+cư|Căn\s+hộ|Phòng|Tòa\s+nhà|Building|Landmark|Block)\s*([A-Z]|\d+)',
      r'^(Lotte|Cửa\s+hàng|Bệnh\s+viện|Trường|Bưu\s+cục|Shop|Aeon|Vincom|Big\s*C|GO!|Coop\s*Mart|Co\.op\s*Mart|Emart|Mega\s*Market|Siêu\s+thị|TTTM|Trung\s+tâm\s+thương\s+mại)',
    ];

    for (final pattern in specificPatterns) {
      final regex = RegExp(pattern, caseSensitive: false);
      if (regex.hasMatch(normalized)) {
        return Constant.limitDistance.toDouble();
      }
    }
    return Constant.limitAbsAddrDistance.toDouble();
  }
}
