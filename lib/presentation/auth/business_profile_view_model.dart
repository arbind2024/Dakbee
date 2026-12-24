import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/string_constants.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/base_view_model.dart';
import 'welcome_view.dart';

class BusinessProfileViewModel extends BaseViewModel {
  final TextEditingController businessNameController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  String userName = 'User';
  String businessType = '';
  String state = '';
  bool noGst = false;

  final businessTypes = const [
    'Manufacturer',
    'Trader / Wholesaler',
    'Retailer',
    'Logistics Company',
    'Individual Shipper',
  ];

  final states = const [
    'Maharashtra',
    'Gujarat',
    'Karnataka',
    'Delhi',
    'Tamil Nadu',
    'Rajasthan',
    'Uttar Pradesh',
  ];

  void init({required String userName}) {
    this.userName = userName;
    businessNameController.addListener(notifyListeners);
    gstController.addListener(notifyListeners);
    addressController.addListener(notifyListeners);
    cityController.addListener(notifyListeners);
    pinController.addListener(notifyListeners);
  }

  bool get canContinue =>
      businessNameController.text.trim().length >= 2 && isPickupLocationValid;

  bool get isPickupLocationValid =>
      cityController.text.trim().length >= 2 && state.isNotEmpty;

  void onBusinessTypeSelected(String value) {
    businessType = value;
    notifyListeners();
  }

  void onStateSelected(String value) {
    state = value;
    notifyListeners();
  }

  void toggleNoGst(bool? value) {
    noGst = value ?? false;
    if (noGst) gstController.clear();
    notifyListeners();
  }

  Future<void> continueNext() async {
    if (isBusy) return;
    if (businessNameController.text.trim().length < 2) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseEnterBusinessName,
        isError: true,
      );
      return;
    }
    if (!isPickupLocationValid) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseCompletePickupLocation,
        isError: true,
      );
      return;
    }
    setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await AuthSessionHelper.saveCustomerBaseLocation(
        '${cityController.text.trim()}, $state',
      );
      await AuthSessionHelper.markProfileCompleted();
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: WelcomeView(userName: userName),
      );
    } finally {
      setBusy(false);
    }
  }

  Future<void> skip() async {
    await AuthSessionHelper.markProfileCompleted();
    RoutingHelper.pushAndRemoveUntilToScreen(
      screen: WelcomeView(userName: userName),
    );
  }

  @override
  void dispose() {
    businessNameController.dispose();
    gstController.dispose();
    addressController.dispose();
    cityController.dispose();
    pinController.dispose();
    super.dispose();
  }
}

List<TextInputFormatter> pinFormatters() => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(6),
];
