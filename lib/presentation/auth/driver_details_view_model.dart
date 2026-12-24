import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/string_constants.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/base_view_model.dart';
import 'add_vehicle_view.dart';

class DriverDetailsViewModel extends BaseViewModel {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController aadhaarController = TextEditingController();
  final TextEditingController baseLocationController = TextEditingController();
  final TextEditingController dlController = TextEditingController();

  String userName = 'User';
  double completionPercent = 0.6;
  bool dlFrontUploaded = false;
  bool dlBackUploaded = false;

  void init({required String userName}) {
    this.userName = userName;
    nameController.text = userName == 'User' ? '' : userName;
    nameController.addListener(notifyListeners);
    baseLocationController.addListener(notifyListeners);
  }

  bool get canSave =>
      nameController.text.trim().length >= 2 && isBaseLocationValid;

  bool get isBaseLocationValid =>
      baseLocationController.text.trim().length >= 3;

  Future<void> pickDob(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 18),
    );
    if (picked == null) return;
    dobController.text = DateFormat('MM/dd/yyyy').format(picked);
    notifyListeners();
  }

  void toggleDlFront() {
    dlFrontUploaded = !dlFrontUploaded;
    notifyListeners();
  }

  void toggleDlBack() {
    dlBackUploaded = !dlBackUploaded;
    notifyListeners();
  }

  Future<void> saveDetails() async {
    if (isBusy) return;
    if (nameController.text.trim().length < 2) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseEnterName,
        isError: true,
      );
      return;
    }
    if (!isBaseLocationValid) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseEnterBaseLocation,
        isError: true,
      );
      return;
    }
    setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await AuthSessionHelper.saveDriverBaseLocation(
        baseLocationController.text,
      );
      RoutingHelper.pushToScreen(
        screen: AddVehicleView(userName: userName),
      );
    } finally {
      setBusy(false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    dobController.dispose();
    aadhaarController.dispose();
    baseLocationController.dispose();
    dlController.dispose();
    super.dispose();
  }
}

List<TextInputFormatter> aadhaarFormatters() => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(12),
];
