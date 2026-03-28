import 'package:client/core/constants/app_constants.dart';

/// Validates user input for auth forms.
class Validators {
  Validators._();

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên đăng nhập';
    }
    if (value.length < AppConstants.minUsernameLength) {
      return 'Tên đăng nhập ít nhất ${AppConstants.minUsernameLength} ký tự';
    }
    if (value.length > AppConstants.maxUsernameLength) {
      return 'Tên đăng nhập tối đa ${AppConstants.maxUsernameLength} ký tự';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return 'Chỉ chấp nhận chữ cái, số và dấu gạch dưới';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'Mật khẩu ít nhất ${AppConstants.minPasswordLength} ký tự';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value != password) {
      return 'Mật khẩu xác nhận không khớp';
    }
    return null;
  }

  static String? displayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên hiển thị';
    }
    return null;
  }

  static String? totpCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mã xác thực';
    }
    if (value.length != 6 || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Mã xác thực phải gồm 6 chữ số';
    }
    return null;
  }
}
