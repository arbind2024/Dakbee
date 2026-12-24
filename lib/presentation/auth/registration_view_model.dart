import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/constants/shared_prefs_constants.dart';
import '../../core/constants/string_constants.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/helper/validation_helper.dart';
import '../../core/models/base_view_model.dart';
import 'customer_registration_view.dart';
import 'fleet_setup_view.dart';

class RegistrationViewModel extends BaseViewModel {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String countryCode = '+91';
  String mobileNumber = '';
  UserRole selectedRole = UserRole.customer;
  String? photoPath;
  String dateOfBirth = '';
  String gender = '';
  String preferredLanguage = 'English';

  final genders = const ['Male', 'Female', 'Other', 'Prefer not to say'];
  final languages = const ['English', 'Hindi', 'Marathi', 'Gujarati', 'Tamil'];

  void init({
    required String countryCode,
    required String mobileNumber,
    UserRole? selectedRole,
  }) {
    this.countryCode = countryCode;
    this.mobileNumber = mobileNumber;
    if (selectedRole != null) this.selectedRole = selectedRole;
    nameController.addListener(notifyListeners);
    emailController.addListener(notifyListeners);
  }

  bool get canContinue => nameController.text.trim().length >= 2;

  Future<void> pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    photoPath = file.path;
    notifyListeners();
  }

  Future<void> pickDateOfBirth(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 18),
    );
    if (picked == null) return;
    dateOfBirth = DateFormat('MM/dd/yyyy').format(picked);
    dobController.text = dateOfBirth;
    notifyListeners();
  }

  void onGenderSelected(String value) {
    gender = value;
    notifyListeners();
  }

  void onLanguageSelected(String value) {
    preferredLanguage = value;
    notifyListeners();
  }

  Future<void> continueNext() async {
    if (isBusy) return;
    final name = nameController.text.trim();
    if (name.length < 2) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseEnterName,
        isError: true,
      );
      return;
    }

    final email = emailController.text.trim();
    if ((email.isNotEmpty || selectedRole == UserRole.driver) &&
        ValidationHelper.validateEmailAddress(email) != null) {
      AppHelper.showSnackBar(
        message: ValidationHelper.validateEmailAddress(email)!,
        isError: true,
      );
      return;
    }

    setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      await SharedPrefHelper.setString(SharedPrefs.userName, name);
      await SharedPrefHelper.setString(
        SharedPrefs.userRole,
        selectedRole.label,
      );
      _routeByRole(name);
    } finally {
      setBusy(false);
    }
  }

  Future<void> skipForNow() async {
    if (selectedRole == UserRole.driver ||
        selectedRole == UserRole.fleetOwner) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseEnterName,
        isError: true,
      );
      return;
    }
    final name = nameController.text.trim().isEmpty
        ? 'User'
        : nameController.text.trim();
    await SharedPrefHelper.setString(SharedPrefs.userName, name);
    await SharedPrefHelper.setString(SharedPrefs.userRole, selectedRole.label);
    _routeByRole(name);
  }

  void _routeByRole(String name) {
    if (selectedRole == UserRole.customer) {
      RoutingHelper.pushToScreen(
        screen: CustomerRegistrationView(
          userName: name,
          mobileNumber: mobileNumber,
          email: emailController.text.trim(),
        ),
      );
      return;
    }
    if (selectedRole == UserRole.fleetOwner) {
      RoutingHelper.pushToScreen(
        screen: FleetSetupView(
          userName: name,
          mobileNumber: mobileNumber,
          email: emailController.text.trim(),
        ),
      );
      return;
    }
    RoutingHelper.pushToScreen(
      screen: FleetSetupView(
        userName: name,
        mobileNumber: mobileNumber,
        email: emailController.text.trim(),
        role: UserRole.driver,
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    dobController.dispose();
    super.dispose();
  }
}
