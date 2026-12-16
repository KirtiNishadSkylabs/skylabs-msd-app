import '../constants/app_strings.dart';

class Validators {
  Validators._();

  static final _emailRegex = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
  );

  static const phoneLength = 10;

  // Indian mobile numbers: 10 digits starting with 6-9 (+91 is not part of it).
  static final _phoneRegex = RegExp(r'^[6-9]\d{9}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.emailRequired;
    if (v.length > 254 || !_emailRegex.hasMatch(v)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  static const otpLength = 6;

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.otpRequired;
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return AppStrings.otpInvalid;
    return null;
  }

  static const pincodeLength = 6;

  static String? fullName(String? value) =>
      (value?.trim().length ?? 0) < 2 ? AppStrings.nameRequired : null;

  static String? address(String? value) =>
      (value?.trim().isEmpty ?? true) ? AppStrings.addressRequired : null;

  static String? city(String? value) =>
      (value?.trim().isEmpty ?? true) ? AppStrings.cityRequired : null;

  static String? state(String? value) =>
      (value?.trim().isEmpty ?? true) ? AppStrings.stateRequired : null;

  static String? pincode(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.pincodeRequired;
    if (!RegExp(r'^[1-9]\d{5}$').hasMatch(v)) return AppStrings.pincodeInvalid;
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return AppStrings.phoneRequired;
    if (!_phoneRegex.hasMatch(v)) return AppStrings.phoneInvalid;
    return null;
  }
}
