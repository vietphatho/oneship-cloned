import 'package:flutter_test/flutter_test.dart';
import 'package:oneship_mobile/core/utils/validators.dart';

void main() {
  // Validators.validateIdPackage
  group('Validators.validateIdPackage', () {
    test('returns error when value is empty', () {
      final result = Validators.validateIdPackage('PREFIX12345678', '');
      expect(result, isNotNull);
    });

    test('returns error when value length < 8', () {
      final result = Validators.validateIdPackage('PREFIX12345678', '1234567');
      expect(result, isNotNull);
    });

    test('valid when value matches last 8 chars exactly', () {
      final origin = 'PREFIX12345678';
      final value = '12345678';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNull);
    });

    test('valid when value (>=8) matches end of origin (longer than 8)', () {
      final origin = 'PREFX12345678';
      final value = 'X12345678'; // length 9, matches suffix
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNull);
    });

    test('trims input and origin before matching', () {
      final origin = '  PREF12345678  ';
      final value = ' 12345678 ';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNull);
    });

    test('invalid when value does not match suffix', () {
      final origin = 'PREFIX12345678';
      final value = '87654321';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNotNull);
    });

    test('invalid when origin shorter than 8 and value length >=8', () {
      final origin = 'ABC123'; // shorter than 8
      final value = 'ABC12345';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNotNull);
    });

    // actual data
    test('more than 8 characters', () {
      final origin = '019ae75d-c335-7663-a652-76762198bac0';
      final value = '6762198bac0';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNull);
    });

    test('less than 8 characters', () {
      final origin = '019ae75d-c335-7663-a652-76762198bac0';
      final value = '8bac0';
      final result = Validators.validateIdPackage(origin, value);
      expect(result, isNotNull);
    });
  });

  // Validators.validateRequiredPhoneNum
  group('Validators.validateRequiredPhoneNum', () {
    test('empty phone number', () {
      String testData = "";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNotNull);
    });

    test('valid phone number', () {
      String testData = "0587883055";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNull);
    });

    test('valid phone number', () {
      String testData = "0907895249";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNull);
    });

    test('13 characters phone number', () {
      String testData = "09078952491223";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNotEmpty);
    });

    test('11 characters phone number', () {
      String testData = "09078952491";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNotEmpty);
    });

    test('12 characters phone number', () {
      String testData = "090789524912";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNotEmpty);
    });

    test('9 characters phone number', () {
      String testData = "090789524";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNotEmpty);
    });

    test('VN national code phone number', () {
      String testData = "+84587883055";
      final result = Validators.validateRequiredPhoneNum(testData);
      expect(result, isNull);
    });
  });

  // Validate pw
  group('Validate pw', () {
    test('less than 6 characters pw', () {
      String testData = "1";
      final result = Validators.validatePwd(testData);
      expect(result, isNotEmpty);
    });

    test('more than 6 characters pw', () {
      String testData =
          "12345678978978978977897897897897897897545645645645645645645678mkalskfljkaljskljkalsfjklajsklfjkalsjfklasknma,snvklansmlcas";
      final result = Validators.validatePwd(testData);
      expect(result, isNull);
    });

    test('6 characters pw', () {
      String testData = "123456";
      final result = Validators.validatePwd(testData);
      expect(result, isNull);
    });
  });
}
