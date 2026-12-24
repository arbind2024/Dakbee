import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/string_constants.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/validation_helper.dart';
import '../../core/models/app_location.dart';
import '../../core/models/base_view_model.dart';
import '../../core/repository/app_repository.dart';
import '../../core/utils/data_state.dart';
import '../../core/utils/upper_case_text_formatter.dart';
import 'login_view.dart';

class FleetSetupViewModel extends BaseViewModel {
  final TextEditingController ownerNameController = TextEditingController();
  final TextEditingController tradeNameController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController panController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final AppRepository _repository = injector<AppRepository>();

  String userName = 'User';
  String state = '';
  UserRole role = UserRole.fleetOwner;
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

  Future<void> init({
    required String userName,
    required String mobileNumber,
    required String email,
    UserRole role = UserRole.fleetOwner,
  }) async {
    this.userName = userName;
    this.role = role;
    ownerNameController.text = userName == 'User' ? '' : userName;
    mobileController.text = mobileNumber;
    emailController.text = email;
    for (final controller in [
      ownerNameController,
      tradeNameController,
      companyController,
      gstController,
      panController,
      mobileController,
      emailController,
      passwordController,
      addressLine1Controller,
      addressLine2Controller,
      cityController,
      pinController,
      licenseController,
      remarksController,
    ]) {
      controller.addListener(_onFormChanged);
    }

    final saved = await AuthSessionHelper.getDriverBaseLocation();
    if (saved.isNotEmpty && cityController.text.isEmpty) {
      final parts = saved.split(',');
      cityController.text = parts.first.trim();
      if (parts.length > 1 && states.contains(parts.last.trim())) {
        state = parts.last.trim();
      }
      notifyListeners();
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

  void onBaseLocationSelected(AppLocation location) {
    cityController.text = location.city;
    state = location.state;
    _onFormChanged();
  }

  void onStateSelected(String value) {
    state = value;
    _onFormChanged();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  Future<void> registerAccount() async {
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
          'roleId': role == UserRole.driver ? 3 : 2,
          'name': ownerNameController.text.trim(),
          if (role != UserRole.driver) ...{
            'tradeName': tradeNameController.text.trim(),
            'companyName': companyController.text.trim(),
            'gstNumber': gstController.text.trim().toUpperCase(),
            'panNumber': panController.text.trim().toUpperCase(),
          },
          'addressLine1': addressLine1Controller.text.trim(),
          'addressLine2': addressLine2Controller.text.trim(),
          'pincode': pinController.text.trim(),
          'city': cityController.text.trim(),
          'state': state,
          'licenseNumber': licenseController.text.trim(),
          'kycStatus': role == UserRole.driver ? 'UNVERIFIED' : 'VERIFIED',
          'isBaseLocation': true,
          'remarks': remarksController.text.trim(),
          'source': 'mobile',
        },
      );

      if (responseState is DataFailed<Map<String, dynamic>>) {
        apiError = responseState.error ?? '$_accountType registration failed.';
        return;
      }

      final response = responseState.data;
      if (response == null || response['status'] == false) {
        final message = response?['message']?.toString();
        apiError = message?.isNotEmpty == true
            ? message
            : '$_accountType registration failed.';
        return;
      }

      final message = response['message']?.toString();
      await AuthSessionHelper.clearSession();
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: LoginView(initialRole: role),
      );
      AppHelper.showSnackBar(
        message: message?.trim().isNotEmpty == true
            ? message!
            : '$_accountType registration successful. Please log in.',
      );
    } catch (error) {
      apiError = '$_accountType registration failed: $error';
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  String get _accountType => role == UserRole.driver ? 'Driver' : 'Fleet';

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
    if (role != UserRole.driver) {
      if (tradeNameController.text.trim().isEmpty) {
        errors['tradeName'] = 'Enter your trade name.';
      }
      if (companyController.text.trim().isEmpty) {
        errors['companyName'] = 'Enter your company name.';
      }
      final gst = gstController.text.trim().toUpperCase();
      if (gst.isEmpty) {
        errors['gstNumber'] = 'Enter your GST number.';
      } else if (!RegExp(
        r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
      ).hasMatch(gst)) {
        errors['gstNumber'] = 'Enter a valid 15-character GSTIN.';
      }
      final pan = panController.text.trim().toUpperCase();
      if (pan.isEmpty) {
        errors['panNumber'] = 'Enter your PAN number.';
      } else if (!RegExp(r'^[A-Z]{5}\d{4}[A-Z]$').hasMatch(pan)) {
        errors['panNumber'] = 'Enter a valid 10-character PAN.';
      }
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
    if (licenseController.text.trim().isEmpty) {
      errors['licenseNumber'] = 'Enter your license number.';
    }
    return errors;
  }

  @override
  void dispose() {
    ownerNameController.dispose();
    tradeNameController.dispose();
    companyController.dispose();
    gstController.dispose();
    panController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    pinController.dispose();
    licenseController.dispose();
    remarksController.dispose();
    super.dispose();
  }
}

List<TextInputFormatter> panFormatters() => [
  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
  LengthLimitingTextInputFormatter(10),
  UpperCaseTextFormatter(),
];
