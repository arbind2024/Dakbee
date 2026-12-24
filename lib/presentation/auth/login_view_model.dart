import 'package:flutter/material.dart';

import '../../core/constants/shared_prefs_constants.dart';
import '../../core/constants/string_constants.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/helper/validation_helper.dart';
import '../../core/models/base_view_model.dart';
import '../../core/repository/app_repository.dart';
import '../../core/utils/data_state.dart';
import '../shell/app_shell_view.dart';

class LoginViewModel extends BaseViewModel {
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AppRepository _repository = injector<AppRepository>();

  UserRole selectedRole = UserRole.customer;
  bool isValid = false;
  bool isPasswordVisible = false;
  String? apiError;

  void init({UserRole initialRole = UserRole.customer}) {
    selectedRole = initialRole;
    identifierController.addListener(_validateLogin);
    passwordController.addListener(_validateLogin);
  }

  void onRoleChanged(UserRole role) {
    selectedRole = role;
    apiError = null;
    _validateLogin();
    notifyListeners();
  }

  bool get usesPasswordLogin => true;

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  void _validateLogin() {
    apiError = null;
    final identifier = identifierController.text.trim();
    isValid =
        ValidationHelper.isMobileValid(identifier) &&
        passwordController.text.isNotEmpty;
    notifyListeners();
  }

  Future<void> login() async {
    if (isBusy) return;

    final identifier = identifierController.text.trim();
    final password = passwordController.text;
    if (!ValidationHelper.isMobileValid(identifier) || password.isEmpty) {
      apiError = StringConstants.enterValidLoginDetails;
      notifyListeners();
      return;
    }

    final roleId = switch (selectedRole) {
      UserRole.customer => 1,
      UserRole.fleetOwner => 2,
      UserRole.driver => 3,
    };

    setBusy(true);
    apiError = null;
    notifyListeners();
    try {
      final result = await _repository.adminLogin(
        data: {
          'email': '',
          'mobile': identifier,
          'password': password,
          'roleId': roleId,
        },
      );

      if (result is DataFailed<Map<String, dynamic>>) {
        apiError = result.error ?? StringConstants.loginFailed;
        return;
      }

      final response = result.data;
      if (response == null || response['status'] != true) {
        final message = response?['message']?.toString();
        apiError = message?.isNotEmpty == true
            ? message!
            : StringConstants.loginFailed;
        return;
      }

      final token = response['token']?.toString().trim();
      if (token == null || token.isEmpty) {
        apiError = StringConstants.loginFailed;
        return;
      }

      final user = response['user'];
      final userId = user is Map ? user['id']?.toString() : null;
      if (userId == null || userId.isEmpty) {
        apiError = StringConstants.loginFailed;
        return;
      }

      await AuthSessionHelper.saveAuthTokens(
        accessToken: token,
        userId: userId,
        userName: user is Map
            ? (user['name'] ?? user['fullName'] ?? user['userName'])?.toString()
            : null,
        countryCode: '+91',
        mobileNumber: identifier,
        isProfileCompleted: true,
      );
      await SharedPrefHelper.setString(
        SharedPrefs.userRole,
        selectedRole.label,
      );

      RoutingHelper.pushAndRemoveUntilToScreen(screen: const AppShellView());
    } catch (error) {
      apiError = error.toString();
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
