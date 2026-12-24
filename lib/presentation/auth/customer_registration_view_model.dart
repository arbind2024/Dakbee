import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/string_constants.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/validation_helper.dart';
import '../../core/models/base_view_model.dart';
import '../../core/repository/app_repository.dart';
import '../../core/utils/data_state.dart';
import '../../core/utils/upper_case_text_formatter.dart';
import 'login_view.dart';

class CustomerRegistrationViewModel extends BaseViewModel {
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController panController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final AppRepository _repository = injector<AppRepository>();

  String userName = 'User';
  String state = '';
  String? apiError;
  final Map<String, String> fieldErrors = {};
  bool _validationAttempted = false;
  bool isPasswordVisible = false;

  final states = const [
    'Andhra Pradesh',
    'Assam',
    'Bihar',
    'Delhi',
    'Gujarat',
    'Haryana',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Punjab',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  void init({
    required String userName,
    required String mobileNumber,
    required String email,
  }) {
    this.userName = userName;
    ownerNameController.text = userName == 'User' ? '' : userName;
    mobileController.text = mobileNumber;
    emailController.text = email;

    for (final controller in [
      ownerNameController,
      panController,
      mobileController,
      emailController,
      passwordController,
      addressLine1Controller,
      addressLine2Controller,
      cityController,
      pinController,
      remarksController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  bool get canContinue => _collectValidationErrors().isEmpty;

  void _onFormChanged() {
    apiError = null;
    if (_validationAttempted) {
      fieldErrors
        ..clear()
        ..addAll(_collectValidationErrors());
    }
    notifyListeners();
  }

  void onStateSelected(String value) {
    state = value;
    _onFormChanged();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  Future<void> registerCustomer() async {
    if (isBusy) return;
    _validationAttempted = true;
    apiError = _validateFields();
    if (apiError != null) {
      notifyListeners();
      return;
    }

    setBusy(true);
    apiError = null;
    notifyListeners();
    try {
      final responseState = await _repository.signup(
        data: {
          'mobile': mobileController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
          'roleId': '1',
          'name': ownerNameController.text.trim(),
          'panNumber': panController.text.trim().toUpperCase(),
          'addressLine1': addressLine1Controller.text.trim(),
          'addressLine2': addressLine2Controller.text.trim(),
          'pincode': pinController.text.trim(),
          'city': cityController.text.trim(),
          'state': state,
          'kycStatus': 'VERIFIED',
          'isBaseLocation': true,
          'remarks': remarksController.text.trim(),
          'source': 'mobile',
        },
      );

      if (responseState is DataFailed<Map<String, dynamic>>) {
        apiError = responseState.error ?? 'Customer registration failed.';
        return;
      }

      final response = responseState.data;
      if (response == null || response['status'] == false) {
        final message = response?['message']?.toString();
        apiError = message?.isNotEmpty == true
            ? message
            : 'Customer registration failed.';
        return;
      }

      final message = response['message']?.toString();
      await AuthSessionHelper.clearSession();
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: const LoginView(initialRole: UserRole.customer),
      );
      AppHelper.showSnackBar(
        message: message?.trim().isNotEmpty == true
            ? message!
            : 'Customer registration successful. Please log in.',
      );
    } catch (error) {
      apiError = 'Customer registration failed: $error';
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  String? _validateFields() {
    fieldErrors
      ..clear()
      ..addAll(_collectValidationErrors());
    return fieldErrors.isEmpty ? null : fieldErrors.values.first;
  }

  Map<String, String> _collectValidationErrors() {
    final errors = <String, String>{};
    if (ownerNameController.text.trim().length < 2) {
      errors['name'] = StringConstants.pleaseEnterOwnerName;
    }
    final mobile = mobileController.text.trim();
    if (mobile.isEmpty) {
      errors['mobile'] = 'Enter your mobile number.';
    } else if (!ValidationHelper.isMobileValid(mobile)) {
      errors['mobile'] = 'Enter a valid 10-digit Indian mobile number.';
    }
    final emailError = ValidationHelper.validateEmailAddress(
      emailController.text,
    );
    if (emailError != null) errors['email'] = emailError;
    if (passwordController.text.isEmpty) {
      errors['password'] = 'Enter a password.';
    } else if (passwordController.text.length < 6) {
      errors['password'] = 'Password must be at least 6 characters.';
    }
    final pan = panController.text.trim().toUpperCase();
    if (pan.isEmpty) {
      errors['panNumber'] = 'Enter your PAN number.';
    } else if (!RegExp(r'^[A-Z]{5}\d{4}[A-Z]$').hasMatch(pan)) {
      errors['panNumber'] = 'Enter a valid 10-character PAN.';
    }
    if (addressLine1Controller.text.trim().isEmpty) {
      errors['addressLine1'] = 'Enter address line 1.';
    }
    final pin = pinController.text.trim();
    if (pin.isEmpty) {
      errors['pincode'] = 'Enter your PIN code.';
    } else if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      errors['pincode'] = 'Enter a valid 6-digit PIN code.';
    }
    if (cityController.text.trim().isEmpty) {
      errors['city'] = 'Enter your city.';
    }
    if (state.isEmpty) {
      errors['state'] = 'Select your state.';
    }
    return errors;
  }

  @override
  void dispose() {
    ownerNameController.dispose();
    panController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    pinController.dispose();
    remarksController.dispose();
    super.dispose();
  }
}

List<TextInputFormatter> customerPanFormatters() => [
  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
  LengthLimitingTextInputFormatter(10),
  UpperCaseTextFormatter(),
];
