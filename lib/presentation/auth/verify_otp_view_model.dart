import 'dart:async';

import '../../core/constants/shared_prefs_constants.dart';
import '../../core/constants/string_constants.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/base_view_model.dart';
import 'registration_view.dart';
import 'welcome_view.dart';

class VerifyOtpViewModel extends BaseViewModel {
  String countryCode = '+91';
  String mobileNumber = '';
  UserRole selectedRole = UserRole.customer;
  String otp = '';
  bool hasOtpError = false;
  int resendSeconds = 30;
  Timer? _timer;

  void init({
    required String countryCode,
    required String mobileNumber,
    required UserRole selectedRole,
  }) {
    this.countryCode = countryCode;
    this.mobileNumber = mobileNumber;
    this.selectedRole = selectedRole;
    _startResendTimer();
  }

  String get formattedNumber => '$countryCode $mobileNumber';

  bool get isOtpComplete => otp.length == 6;

  bool get canResend => resendSeconds <= 0;

  String get resendTimerLabel {
    final minutes = (resendSeconds ~/ 60).toString();
    final seconds = (resendSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void onOtpChanged(String code) {
    otp = code;
    if (hasOtpError) hasOtpError = false;
    notifyListeners();
  }

  void _startResendTimer() {
    _timer?.cancel();
    resendSeconds = 30;
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds <= 1) {
        resendSeconds = 0;
        timer.cancel();
      } else {
        resendSeconds -= 1;
      }
      notifyListeners();
    });
  }

  Future<void> resendOtp() async {
    if (!canResend || isBusy) return;
    setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      AppHelper.showSnackBar(message: StringConstants.otpResent);
      _startResendTimer();
    } finally {
      setBusy(false);
    }
  }

  Future<void> verifyOtp() async {
    if (!isOtpComplete || isBusy) return;

    setBusy(true);
    hasOtpError = false;
    notifyListeners();

    try {
      // UI-only: accept any 6-digit OTP
      await Future.delayed(const Duration(milliseconds: 700));

      final profileCompleted = await AuthSessionHelper.isProfileCompleted();
      final existingName =
          await SharedPrefHelper.getString(SharedPrefs.userName);

      await AuthSessionHelper.saveAuthTokens(
        accessToken: 'ui_mock_token',
        refreshToken: 'ui_mock_refresh',
        userId: 'ui_user',
        userName: existingName,
        countryCode: countryCode,
        mobileNumber: mobileNumber,
        isProfileCompleted: profileCompleted,
      );
      await SharedPrefHelper.setString(
        SharedPrefs.userRole,
        selectedRole.label,
      );

      if (profileCompleted && existingName != null && existingName.isNotEmpty) {
        RoutingHelper.pushAndRemoveUntilToScreen(
          screen: WelcomeView(userName: existingName),
        );
      } else {
        RoutingHelper.pushAndRemoveUntilToScreen(
          screen: RegistrationView(
            countryCode: countryCode,
            mobileNumber: mobileNumber,
            selectedRole: selectedRole,
          ),
        );
      }
    } finally {
      setBusy(false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
