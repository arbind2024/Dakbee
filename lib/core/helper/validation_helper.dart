class ValidationHelper {
  static const int minHeightCm = 100;
  static const int maxHeightCm = 250;
  static const int minWeightKg = 30;
  static const int maxWeightKg = 300;
  static const int maxMobileDigits = 10;
  static const int minMobileDigits = 10;

  static final RegExp _emailRegex = RegExp(
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );
  static final RegExp _mobileRegex = RegExp(r'(^[1-9a-zA-Z])');
  static final RegExp _digitsOnlyRegex = RegExp(r'^\d+$');
  static final RegExp _indianMobileRegex = RegExp(r'^[6-9]\d{9}$');

  static final RegExp _nameRegExp = RegExp(
    r'^[a-zA-Z]+(?:\s[a-zA-Z]+)+(?:\s[a-zA-Z]+)?$',
  );

  static int getMinMobileDigits(String? countryCode) => minMobileDigits;
  static int getMaxMobileDigits(String? countryCode) => maxMobileDigits;

  static String? validateEmailAddress(String? email) {
    final value = email?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your email address';
    }
    if (!_emailRegex.hasMatch(value)) {
      return 'Please enter a valid Email ID';
    }
    return null;
  }

  static String? validateRequiredPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    return null;
  }

  static String? validateName(String? name) {
    final hasMatched = _nameRegExp.hasMatch(name ?? '');
    if (!hasMatched) {
      return 'Please enter a valid Name';
    } else {
      return null;
    }
  }

  static bool validatePassword(String value) {
    return validateNewPassword(value) != null;
  }

  static String? validateNewPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter a new password';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password must include an uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Password must include a lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password must include a number';
    }
    if (!RegExp(r'[!@#\$&*~%^(),.?":{}|<>_\-\[\]\\;/+=]').hasMatch(password)) {
      return 'Password must include a special character';
    }
    return null;
  }

  static String? validateConfirmPassword({
    required String? password,
    required String? confirmPassword,
  }) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (password != confirmPassword) {
      return 'New password and confirm password do not match';
    }
    return null;
  }

  static String? validateMobile(String? input, {String? countryCode}) {
    if (input == null || input.trim().isEmpty) {
      return 'Please Enter Mobile Number';
    } else if (!_digitsOnlyRegex.hasMatch(input.trim())) {
      return 'Please enter digits only';
    } else if (!_indianMobileRegex.hasMatch(input.trim())) {
      return 'Enter a valid 10-digit Indian mobile number';
    } else {
      return null;
    }
  }

  static bool isMobileValid(String? input, {String? countryCode}) {
    if (input == null || input.trim().isEmpty) return false;
    return _indianMobileRegex.hasMatch(input.trim());
  }

  static String? validateOTP(String? input) {
    final value = input?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter OTP';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Please enter a valid 6-digit OTP';
    }
    return null;
  }

  static String? validatePIN(String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Please enter PIN';
    } else if (input.trim().length < 4) {
      return 'At least 4 digits required';
    } else if (!_mobileRegex.hasMatch(input)) {
      return 'Invalid PIN';
    } else {
      return null;
    }
  }

  static String? validateEmpty(String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Please enter detail';
    } else {
      return null;
    }
  }

  /// Returns normalized digits without leading zeros, or null if empty/invalid.
  static String? normalizeProfileNumber(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return null;
    return int.parse(trimmed).toString();
  }

  /// Returns a translation key when height is invalid; null when valid or empty.
  static String? heightValidationErrorKey(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final normalized = normalizeProfileNumber(trimmed);
    if (normalized == null) return 'invalidHeight';

    final value = int.parse(normalized);
    if (value < minHeightCm || value > maxHeightCm) {
      return 'heightOutOfRange';
    }
    return null;
  }

  /// Returns a translation key when weight is invalid; null when valid or empty.
  static String? weightValidationErrorKey(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final normalized = normalizeProfileNumber(trimmed);
    if (normalized == null) return 'invalidWeight';

    final value = int.parse(normalized);
    if (value < minWeightKg || value > maxWeightKg) {
      return 'weightOutOfRange';
    }
    return null;
  }
}
