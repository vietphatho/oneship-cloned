import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';

class Validators {
  Validators._();

  static String? validateRequiredPhoneNum(String value) {
    final phone = value.trim();

    final regex = RegExp(r'^(0|\+84)([3|5|7|8|9])[0-9]{8}$');

    if (phone.isEmpty) {
      return "Vui lòng nhập số điện thoại";
    } else if (!regex.hasMatch(phone)) {
      return "Số điện thoại không hợp lệ";
    }

    return null;
  }

  static String? validateOptionalPhoneNum(String value) {
    Pattern pattern =
        r'^\s*(?:\+?(\d{1,3}))?[-. (]*(\d{3})[-. )]*(\d{3})[-. ]*(\d{4})(?: *x(\d+))?\s*$';
    if (value.isEmpty) {
      return null;
    } else if (!RegExp('$pattern').hasMatch(value)) {
      return "Số điện thoại không hợp lệ";
    }
    return null;
  }

  static String? validateRequiredText(String value) {
    if (value.isEmpty) {
      return "Vui lòng nhập thông tin";
    }
    return null;
  }

  static String? validateConfirmPW(String currentPwd, String value) {
    if (value.isEmpty) {
      return "Vui lòng nhập maat khẩu";
    } else if (value != currentPwd) {
      return "Mật khẩu không trùng khớp";
    }
    return null;
  }

  static String? validatePwd(String value) {
    if (value.isEmpty) {
      return "Vui lòng nhập thông tin";
    } else if (value.length < 6) {
      return "Mật khẩu phải ít nhất 6 kí tự";
    }
    return null;
  }

  static String? otpPinValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "";
    } else if (value.length < 4) {
      return "";
    }
    return null;
  }

  static String? cardNumberValidator(String value) {
    if (value.isEmpty) {
      return "Vui lòng nhập thông tin";
    } else if (value.length < 13) {
      return "Số tài khoản phải từ 13 số";
    }
    return null;
  }

  static String? validateBankAccountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập số tài khoản';
    }

    final account = value.trim();

    // Chỉ cho phép chữ số
    final regex = RegExp(r'^[0-9]+$');
    if (!regex.hasMatch(account)) {
      return 'Số tài khoản chỉ được chứa chữ số';
    }

    // Độ dài thông thường (tùy ngân hàng 8–16)
    if (account.length < 4 || account.length > 20) {
      return 'Số tài khoản không hợp lệ (phải từ 9 - 20 chữ số)';
    }

    return null; // hợp lệ
  }

  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập họ và tên';
    }

    final name = value.trim();

    // Chỉ cho phép chữ cái (có dấu tiếng Việt) và khoảng trắng
    final regex = RegExp(r"^[a-zA-ZÀ-ỹ\s]+$");
    if (!regex.hasMatch(name)) {
      return 'Họ tên chỉ được chứa chữ cái và khoảng trắng';
    }

    // Không cho phép nhiều khoảng trắng liền nhau
    if (name.contains(RegExp(r'\s{2,}'))) {
      return 'Họ tên không được chứa nhiều khoảng trắng liên tiếp';
    }

    // Có ít nhất 2 từ
    final parts = name.split(' ');
    if (parts.length < 2) {
      return 'Vui lòng nhập đầy đủ họ và tên';
    }

    // Không nên quá ngắn
    if (name.length < 4) {
      return 'Họ tên quá ngắn';
    }

    return null; // ✅ hợp lệ
  }

  static String? validateNationalId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập số CMND/CCCD';
    }

    final id = value.trim();

    // Chỉ cho phép ký tự số
    if (!RegExp(r'^\d+$').hasMatch(id)) {
      return 'Số CMND/CCCD chỉ được chứa chữ số';
    }

    // Kiểm tra độ dài 9 hoặc 12
    if (id.length != 9 && id.length != 12) {
      return 'Số CMND/CCCD phải có 9 hoặc 12 chữ số';
    }

    // Có thể thêm kiểm tra đầu số hợp lệ nếu muốn (tùy yêu cầu)
    // Ví dụ: CCCD thường bắt đầu bằng mã tỉnh (00-99), nhưng không cần bắt buộc

    return null; // ✅ Hợp lệ
  }

  static String? validateWithdrawAmount(String value) {
    if (value.trim().isEmpty) {
      return 'Vui lòng nhập số tiền muốn rút';
    }

    final amount = int.tryParse(value.trim().replaceAll(".", ""));
    if (amount != null && amount >= Constant.minTopUpAmount) {
      return null;
    }
    String minWithdrawAmount = StringUtils.formatCurrency(
      Constant.minTopUpAmount,
      withUnit: true,
    );
    return "${"min_withdraw_money".tr()} $minWithdrawAmount";
  }

  static String? validateScannedTrackingCode({
    required String origin,
    required String scanned,
  }) {
    if (scanned.trim() == origin.trim()) {
      return null;
    }
    return "not_match_scanned_tracking_code".tr();
  }

  static String? validateIdPackage(String originIdPackage, String value) {
    var val = value.trim();
    if (val.isEmpty) {
      return "please_enter_id_package".tr();
    } else if (val.length < 8) {
      return "id_package_instruction".tr();
    } else if (val.length > 8) {
      val = val.substring(val.length - 8, val.length);
    }

    final origin = originIdPackage.trim();
    if (origin.endsWith(val)) {
      return null;
    }
    return "invalid_id_package".tr();
  }

  static String? validateRequiredBirthDate(String value) {
    if (value.isEmpty) {
      return "error_empty_birth_date".tr();
    }

    try {
      var birthDate = DateFormat(Constant.defaultDateFormat).parseStrict(value);
      if (birthDate.isAfter(DateTime.now())) {
        return "error_invalid_birth_date".tr();
      }
      return null;
    } catch (e) {
      return "error_invalid_birth_date".tr();
    }
  }
}
