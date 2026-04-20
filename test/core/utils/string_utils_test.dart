import 'package:flutter_test/flutter_test.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';

void main() {
  group("test StringUtils", () {
    test("test normalized characters", () {
      final String normalized = StringUtils.normalize("Hồ Chí Minh");
      expect(normalized, "ho chi minh");
    });

    test("test normalized characters", () {
      final String normalized = StringUtils.normalize("Hồ Việt Phát");
      expect(normalized, "ho viet phat");
    });
  });
}
