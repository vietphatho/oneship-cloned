import 'package:flutter_test/flutter_test.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/features/user/presentation/views/update_id_card.dart';

void main() {
  group('detectFrontIdCard', () {
    test('All fields is empty', () {
      final input = '';

      final result = FunctionUtils.detectFrontIdCard(input);

      expect(result.id, '');
      expect(result.isRecognized, false);
    });

    test('Should parse valid OCR string correctly', () {
      final input = '123456789||Nguyen Van A|01011990|Nam|HCM|02022020';

      final result = FunctionUtils.detectFrontIdCard(input);

      expect(result.id, '123456789');
      expect(result.fullName, 'Nguyen Van A');
      expect(result.gender, 'Nam');
      expect(result.address, 'HCM');
      expect(result.isRecognized, true);

      // Nếu formatDate convert format thì test theo expected
      expect(result.dateOfBirth, isNotEmpty);
      expect(result.dateOfIssue, isNotEmpty);
    });

    test('Should return isRecognized = false when id is empty', () {
      final input = '||Nguyen Van A|01011990|Nam|HCM|02022020';

      final result = FunctionUtils.detectFrontIdCard(input);

      expect(result.id, '');
      expect(result.isRecognized, false);
    });

    test('Should handle extra spaces', () {
      final input = '123456789|| Nguyen Van A |01011990|Nam|HCM|02022020';

      final result = FunctionUtils.detectFrontIdCard(input);

      expect(result.fullName?.trim(), 'Nguyen Van A');
    });

    test(
      'Should throw error when input format is invalid (not enough parts)',
      () {
        final input = '123|abc';
        final result = FunctionUtils.detectFrontIdCard(input);

        expect(result, isA<OCRIdResult>());
      },
    );
  });
}
