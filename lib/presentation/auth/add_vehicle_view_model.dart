import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/constants/shared_prefs_constants.dart';
import '../../core/constants/string_constants.dart';
import '../../core/di/injector.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/app_location.dart';
import '../../core/models/base_view_model.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/services/google_maps_geocoding_service.dart';
import '../../core/utils/data_state.dart';
import 'verification_checklist_view.dart';

class AddVehicleViewModel extends BaseViewModel {
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();
  final TextEditingController baseLocationController = TextEditingController();
  final TextEditingController rcNumberController = TextEditingController();
  final TextEditingController operatingPincodeController =
      TextEditingController();
  final TextEditingController insuranceExpiryController =
      TextEditingController();
  final TextEditingController permitExpiryController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController vehicleCategoryController =
      TextEditingController();
  final TextEditingController containerLengthController =
      TextEditingController();
  final TextEditingController maxWeightController = TextEditingController();
  final TextEditingController baseKmController = TextEditingController();
  final TextEditingController baseFareController = TextEditingController();
  final TextEditingController perKmRateController = TextEditingController();
  final TextEditingController ptlLoadController = TextEditingController();
  final TextEditingController ptlRateController = TextEditingController();
  final TextEditingController ownerMarginController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final AppRepository _repository = injector<AppRepository>();

  String userName = 'User';
  String? vehicleType;
  String bodyType = 'Open';
  String capacityUnit = 'Ton';
  XFile? rcFrontFile;
  XFile? rcBackFile;
  bool returnToCaller = false;
  bool ownedByDriver = false;
  bool isLoadingVehicleTypes = false;
  String? apiError;
  String? vehicleTypesError;
  FleetVehicle? editing;
  double? baseLatitude;
  double? baseLongitude;
  bool hasExistingRate = false;

  List<({String label, String value})> vehicleTypes = [];

  final bodyTypes = const ['Open', 'Container', 'Trailer'];
  final units = const ['Ton', 'Kg'];

  bool get rcFrontUploaded => rcFrontFile != null;
  bool get rcBackUploaded => rcBackFile != null;

  Future<void> init({
    required String userName,
    bool returnToCaller = false,
    bool ownedByDriver = false,
    FleetVehicle? editing,
  }) async {
    this.userName = userName;
    this.returnToCaller = returnToCaller;
    this.ownedByDriver = ownedByDriver;
    this.editing = editing;
    vehicleType = editing?.type;
    vehicleNumberController.addListener(_onFormChanged);
    capacityController.addListener(_onFormChanged);
    baseLocationController.addListener(_onFormChanged);
    rcNumberController.addListener(_onFormChanged);
    operatingPincodeController.addListener(_onFormChanged);
    insuranceExpiryController.addListener(_onFormChanged);
    permitExpiryController.addListener(_onFormChanged);
    remarksController.addListener(_onFormChanged);
    vehicleCategoryController.addListener(_onFormChanged);
    containerLengthController.addListener(_onFormChanged);
    maxWeightController.addListener(_onFormChanged);
    baseKmController.addListener(_onFormChanged);
    baseFareController.addListener(_onFormChanged);
    perKmRateController.addListener(_onFormChanged);
    ptlLoadController.addListener(_onFormChanged);
    ptlRateController.addListener(_onFormChanged);
    ownerMarginController.addListener(_onFormChanged);
    if (editing != null) {
      vehicleNumberController.text = editing.plate;
      vehicleType = editing.type;
      bodyType = editing.body;
      capacityController.text = editing.capacity;
      baseLocationController.text = editing.baseLocation;
      rcNumberController.text = editing.rcNumber;
      notifyListeners();
    } else if (baseLocationController.text.isEmpty) {
      onBaseLocationSelected(AppLocations.connaughtPlace);
    }
    await loadVehicleTypes();
    await _loadExistingRate();
    if (vehicleCategoryController.text.trim().isEmpty &&
        vehicleType != null &&
        vehicleType!.isNotEmpty) {
      vehicleCategoryController.text = vehicleType!;
    }
    notifyListeners();
  }

  Future<void> loadVehicleTypes() async {
    isLoadingVehicleTypes = true;
    vehicleTypesError = null;
    notifyListeners();

    final result = await _repository.getVehicleMasterData();
    if (disposed) return;

    if (result is DataFailed<Map<String, dynamic>>) {
      vehicleTypesError = result.error ?? 'Could not load vehicle types.';
      _keepEditingVehicleType();
      isLoadingVehicleTypes = false;
      notifyListeners();
      return;
    }

    final response = result.data;
    if (response == null || _mapValue(response, 'status') == false) {
      vehicleTypesError =
          _mapValue(
            response ?? const <String, dynamic>{},
            'message',
          )?.toString() ??
          'Could not load vehicle types.';
      vehicleTypes = [];
      _keepEditingVehicleType();
      isLoadingVehicleTypes = false;
      notifyListeners();
      return;
    }

    vehicleTypes = _parseVehicleTypes(response);
    _keepEditingVehicleType();
    if (vehicleTypes.isEmpty) {
      vehicleTypesError = 'No vehicle types are available.';
      vehicleType = null;
    } else if (!vehicleTypes.any((option) => option.value == vehicleType)) {
      vehicleType = vehicleTypes.first.value;
    }
    isLoadingVehicleTypes = false;
    notifyListeners();
  }

  List<({String label, String value})> _parseVehicleTypes(
    Map<String, dynamic> response,
  ) {
    final options = <({String label, String value})>[];
    for (final row in _findVehicleRows(response)) {
      final label = _firstText(row, const [
        'vehicleTypeName',
        'vehicleName',
        'vehicleType',
        'typeName',
        'name',
        'type',
        'category',
      ]);
      if (label == null) continue;
      final value =
          _firstText(row, const [
            'vehicleType',
            'type',
            'vehicleTypeName',
            'name',
            'category',
          ]) ??
          label;
      if (!options.any((option) => option.value == value)) {
        options.add((label: label, value: value));
      }
    }
    if (options.isEmpty) {
      for (final value in _findVehicleNames(response)) {
        if (!options.any((option) => option.value == value)) {
          options.add((label: value, value: value));
        }
      }
    }
    return options;
  }

  List<Map<String, dynamic>> _findVehicleRows(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    if (value is! Map) return const [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      'data',
      'vehicleTypes',
      'vehicleTypeList',
      'vehicleMasterData',
      'vehicleTypeMaster',
      'vehicleMaster',
      'vehicleMasterList',
      'vehicles',
      'items',
      'results',
    ]) {
      final nested = _mapValue(map, key);
      if (nested is List) return _findVehicleRows(nested);
      if (nested is Map) {
        final rows = _findVehicleRows(nested);
        if (rows.isNotEmpty) return rows;
      }
    }
    return const [];
  }

  List<String> _findVehicleNames(dynamic value) {
    if (value is List) {
      return value
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is! Map) return const [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      'data',
      'vehicleTypes',
      'vehicleTypeList',
      'vehicleMasterData',
      'vehicleTypeMaster',
      'vehicleMaster',
      'vehicleMasterList',
      'vehicles',
      'items',
      'results',
    ]) {
      final nested = _mapValue(map, key);
      if (nested is List) return _findVehicleNames(nested);
      if (nested is Map) {
        final names = _findVehicleNames(nested);
        if (names.isNotEmpty) return names;
      }
    }
    return const [];
  }

  String? _firstText(Map<String, dynamic> row, List<String> keys) {
    for (final entry in row.entries) {
      if (!keys.any((key) => key.toLowerCase() == entry.key.toLowerCase())) {
        continue;
      }
      final value = entry.value;
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  dynamic _mapValue(Map<String, dynamic> map, String key) {
    for (final entry in map.entries) {
      if (entry.key.toLowerCase() == key.toLowerCase()) return entry.value;
    }
    return null;
  }

  void _keepEditingVehicleType() {
    final type = editing?.type;
    if (type == null || type.isEmpty) return;
    if (!vehicleTypes.any((option) => option.value == type)) {
      vehicleTypes = [...vehicleTypes, (label: type, value: type)];
    }
    vehicleType = type;
  }

  bool get canSave =>
      vehicleNumberController.text.trim().length >= 4 &&
      vehicleType != null &&
      vehicleType!.isNotEmpty &&
      isBaseLocationValid &&
      (editing != null || _areRegistrationFieldsValid);

  bool get isBaseLocationValid =>
      baseLocationController.text.trim().length >= 3;

  void onBaseLocationSelected(AppLocation location) {
    baseLocationController.text = location.displayName;
    baseLatitude = location.latitude;
    baseLongitude = location.longitude;
    _onFormChanged();
  }

  Future<({double latitude, double longitude})?> _resolveBaseCoordinates() async {
    final latitude = baseLatitude;
    final longitude = baseLongitude;
    if (latitude != null && longitude != null) {
      return (latitude: latitude, longitude: longitude);
    }

    final address = baseLocationController.text.trim();
    if (address.isEmpty) return null;

    try {
      final location = await GoogleMapsGeocodingService().geocode(address);
      final geocodedLatitude = location?.latitude;
      final geocodedLongitude = location?.longitude;
      if (geocodedLatitude != null && geocodedLongitude != null) {
        baseLatitude = geocodedLatitude;
        baseLongitude = geocodedLongitude;
        return (latitude: geocodedLatitude, longitude: geocodedLongitude);
      }
    } catch (_) {}

    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) return null;
      final match = locations.first;
      baseLatitude = match.latitude;
      baseLongitude = match.longitude;
      return (latitude: match.latitude, longitude: match.longitude);
    } catch (_) {
      return null;
    }
  }

  bool get _areRegistrationFieldsValid =>
      _isPositiveNumber(capacityController.text) &&
      RegExp(r'^\d{6}$').hasMatch(operatingPincodeController.text.trim()) &&
      rcNumberController.text.trim().isNotEmpty &&
      rcFrontFile != null &&
      rcBackFile != null &&
      insuranceExpiryController.text.trim().isNotEmpty &&
      permitExpiryController.text.trim().isNotEmpty;

  void _onFormChanged() {
    apiError = null;
    notifyListeners();
  }

  void onVehicleTypeSelected(String value) {
    final previous = vehicleType;
    vehicleType = value;
    final category = vehicleCategoryController.text.trim();
    if (category.isEmpty || category == previous) {
      vehicleCategoryController.text = value;
    }
    _onFormChanged();
  }

  void onBodyTypeSelected(String value) {
    bodyType = value;
    _onFormChanged();
  }

  void onUnitSelected(String value) {
    capacityUnit = value;
    _onFormChanged();
  }

  Future<void> pickRcFront() async {
    final file = await _pickRcFile();
    if (file == null) return;
    rcFrontFile = file;
    _onFormChanged();
  }

  Future<void> pickRcBack() async {
    final file = await _pickRcFile();
    if (file == null) return;
    rcBackFile = file;
    _onFormChanged();
  }

  Future<XFile?> _pickRcFile() async {
    try {
      return await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
    } catch (error) {
      apiError = 'Unable to select document: $error';
      notifyListeners();
      return null;
    }
  }

  Future<void> pickExpiryDate(
    BuildContext context, {
    required bool isInsurance,
  }) async {
    final controller = isInsurance
        ? insuranceExpiryController
        : permitExpiryController;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 30),
    );
    if (picked == null) return;
    controller.text = DateFormat('MM-dd-yyyy').format(picked);
  }

  Future<void> saveVehicle() async {
    if (isBusy) return;
    apiError = _validateFields();
    if (apiError != null) {
      notifyListeners();
      return;
    }
    final selectedVehicleType = vehicleType;
    if (selectedVehicleType == null || selectedVehicleType.isEmpty) {
      apiError = 'Select a vehicle type.';
      notifyListeners();
      return;
    }

    setBusy(true);
    apiError = null;
    notifyListeners();
    try {
      int? savedVehicleId;
      if (editing == null) {
        final userId = await _getUserId();
        if (userId == null || userId.isEmpty) {
          apiError =
              'Could not determine the logged-in user ID. Please sign in again.';
          return;
        }

        final coordinates = await _resolveBaseCoordinates();
        if (coordinates == null) {
          apiError = 'Could not find coordinates for the base location.';
          return;
        }

        final formData = FormData.fromMap({
          'VehicleNumber': vehicleNumberController.text.trim(),
          'Category': selectedVehicleType,
          'BodyType': bodyType,
          'CapacityTons': _capacityInTons,
          'OperatingPincode': operatingPincodeController.text.trim(),
          'BaseLocation': baseLocationController.text.trim(),
          'lat': coordinates.latitude.toString(),
          'lng': coordinates.longitude.toString(),
          'long': coordinates.longitude.toString(),
          'RcNumber': rcNumberController.text.trim(),
          'RcFront': await MultipartFile.fromFile(
            rcFrontFile!.path,
            filename: rcFrontFile!.name,
          ),
          'RcBack': await MultipartFile.fromFile(
            rcBackFile!.path,
            filename: rcBackFile!.name,
          ),
          'InsuranceExpiry': insuranceExpiryController.text.trim(),
          'PermitExpiry': permitExpiryController.text.trim(),
          'Remarks': remarksController.text.trim(),
          'Source': 'Mobile',
          'UserId': userId,
          'DriverId': '',
        });
        final result = await _repository.registerVehicle(data: formData);
        if (result is DataFailed<Map<String, dynamic>>) {
          apiError = result.error ?? 'Vehicle registration failed.';
          return;
        }

        final response = result.data;
        if (response == null || response['status'] != true) {
          final message = response?['message']?.toString();
          apiError = message?.isNotEmpty == true
              ? message
              : 'Vehicle registration failed.';
          return;
        }
        savedVehicleId =
            _vehicleIdFromResponse(response) ??
            await _lookupVehicleId(
              userId: userId,
              vehicleNumber: vehicleNumberController.text.trim(),
            );
        if (savedVehicleId == null) {
          apiError =
              'Vehicle was registered, but its id was missing so the rate was not saved.';
          return;
        }
      } else {
        savedVehicleId = int.tryParse(editing!.id);
      }

      if (savedVehicleId != null) {
        final rateError = await _saveVehicleRate(savedVehicleId);
        if (rateError != null) {
          apiError = rateError;
          return;
        }
      }

      await AuthSessionHelper.saveVehicleBaseLocation(
        baseLocationController.text,
      );
      if (returnToCaller) {
        final store = injector<AppBookingStore>();
        final capacity = capacityController.text.trim().isEmpty
            ? '1 Ton'
            : '${capacityController.text.trim()} $capacityUnit';
        if (editing != null) {
          store.updateVehicle(
            editing!.copyWith(
              plate: vehicleNumberController.text.trim(),
              type: selectedVehicleType,
              body: bodyType,
              capacity: capacity,
              baseLocation: baseLocationController.text.trim(),
              rcNumber: rcNumberController.text.trim(),
            ),
          );
        } else {
          store.addVehicle(
            plate: vehicleNumberController.text.trim(),
            type: selectedVehicleType,
            body: bodyType,
            capacity: capacity,
            baseLocation: baseLocationController.text.trim(),
            rcNumber: rcNumberController.text.trim(),
            ownedByDriver: ownedByDriver,
          );
        }
        AppHelper.showSnackBar(message: 'Vehicle saved');
        RoutingHelper.pop();
        return;
      }
      RoutingHelper.pushToScreen(
        screen: VerificationChecklistView(userName: userName),
      );
    } catch (error) {
      apiError = 'Vehicle registration failed: $error';
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  String? _validateFields() {
    if (vehicleNumberController.text.trim().length < 4) {
      return StringConstants.pleaseEnterVehicleNumber;
    }
    if (!isBaseLocationValid) {
      return StringConstants.pleaseEnterVehicleBaseLocation;
    }
    if (vehicleType == null || vehicleType!.isEmpty) {
      return 'Select a vehicle type.';
    }
    final rateError = _validateRateFields();
    if (rateError != null) return rateError;
    if (editing != null) return null;
    if (!_isPositiveNumber(capacityController.text)) {
      return 'Enter a valid vehicle capacity.';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(operatingPincodeController.text.trim())) {
      return 'Enter a valid 6-digit operating PIN code.';
    }
    if (rcNumberController.text.trim().isEmpty) {
      return 'Enter the vehicle RC number.';
    }
    if (rcFrontFile == null || rcBackFile == null) {
      return 'Upload both front and back photos of the vehicle RC.';
    }
    if (insuranceExpiryController.text.trim().isEmpty) {
      return 'Select the insurance expiry date.';
    }
    if (permitExpiryController.text.trim().isEmpty) {
      return 'Select the permit expiry date.';
    }
    return null;
  }

  String get _capacityInTons {
    final capacity = double.parse(capacityController.text.trim());
    final tons = capacityUnit == 'Kg' ? capacity / 1000 : capacity;
    return tons.toString();
  }

  String? _validateRateFields() {
    final numericFields = {
      'Container length': containerLengthController,
      'Max weight': maxWeightController,
      'Base km': baseKmController,
      'Base fare': baseFareController,
      'Per km rate': perKmRateController,
      'PTL rate': ptlRateController,
      'Owner margin': ownerMarginController,
    };
    for (final entry in numericFields.entries) {
      final text = entry.value.text.trim();
      if (text.isEmpty) continue;
      if (double.tryParse(text) == null) {
        return 'Enter a valid number for ${entry.key}.';
      }
    }
    return null;
  }

  Future<void> _loadExistingRate() async {
    final vehicleId = int.tryParse(editing?.id ?? '');
    if (vehicleId == null) return;
    final ownerId = await _getUserId();
    if (ownerId == null || ownerId.isEmpty) return;

    final result = await _repository.getVehicleRatesByOwnerId(ownerId: ownerId);
    if (result is DataFailed<Map<String, dynamic>> || result.data == null) {
      return;
    }
    final match = _rateForVehicle(result.data!, vehicleId);
    if (match == null) return;

    hasExistingRate = true;
    vehicleCategoryController.text = _rateText(match, const [
      'vehicleCategory',
      'VehicleCategory',
    ]);
    containerLengthController.text = _rateText(match, const [
      'containerLength',
    ]);
    maxWeightController.text = _rateNumber(match, const [
      'maxWeightTon',
      'MaxWeightTon',
    ]);
    baseKmController.text = _rateNumber(match, const ['baseKm', 'BaseKm']);
    baseFareController.text = _rateNumber(match, const [
      'baseFare',
      'BaseFare',
    ]);
    perKmRateController.text = _rateNumber(match, const [
      'perKmRate',
      'PerKmRate',
    ]);
    ptlLoadController.text = _rateText(match, const ['ptlLoad', 'PTLLoad']);
    ptlRateController.text = _rateNumber(match, const ['ptlRate', 'PTLRate']);
    ownerMarginController.text = _rateNumber(match, const [
      'ownerMargin',
      'OwnerMargin',
    ]);
  }

  Future<String?> _saveVehicleRate(int vehicleId) async {
    final ownerId = int.tryParse((await _getUserId()) ?? '');
    if (ownerId == null) {
      return 'Could not determine the owner id for the vehicle rate.';
    }

    final body = <String, dynamic>{
      'id': 0,
      'ownerId': ownerId,
      'vehicleId': vehicleId,
      'vehicleCategory': vehicleCategoryController.text.trim(),
      'containerLength': _rateDecimal(containerLengthController.text),
      'maxWeightTon': _rateValue(maxWeightController.text),
      'baseKm': _rateValue(baseKmController.text).round(),
      'baseFare': _rateValue(baseFareController.text),
      'perKmRate': _rateValue(perKmRateController.text),
      'ptlLoad': ptlLoadController.text.trim(),
      'ptlRate': _rateValue(ptlRateController.text),
      'ownerMargin': _rateValue(ownerMarginController.text),
    };

    if (hasExistingRate) {
      final updated = await _repository.updateVehicleRate(
        vehicleId: vehicleId,
        data: body,
      );
      if (updated is DataSuccess<Map<String, dynamic>> &&
          _isRateSuccess(updated.data)) {
        return null;
      }
      if (updated is DataFailed<Map<String, dynamic>>) {
        return updated.error ?? 'Could not update the vehicle rate.';
      }
    }

    final created = await _repository.addVehicleRate(data: body);
    if (created is DataFailed<Map<String, dynamic>>) {
      return created.error ?? 'Could not save the vehicle rate.';
    }
    if (_isRateSuccess(created.data)) return null;
    final message = created.data?['message']?.toString();
    return message?.isNotEmpty == true
        ? message
        : 'Could not save the vehicle rate.';
  }

  bool _isRateSuccess(Map<String, dynamic>? response) {
    if (response == null) return false;
    if (response['status'] == false) return false;
    final code = int.tryParse('${response['stateCode'] ?? ''}');
    if (code == 204) return false;
    if (code == 200 || response['status'] == true) return true;
    return (response['message']?.toString().toLowerCase() ?? '').contains(
      'success',
    );
  }

  Map<String, dynamic>? _rateForVehicle(
    Map<String, dynamic> response,
    int vehicleId,
  ) {
    final data = _mapValue(response, 'data');
    if (data is! List) return null;
    for (final item in data.whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      final id = int.tryParse('${_mapValue(row, 'vehicleId') ?? ''}');
      if (id == vehicleId) return row;
    }
    return null;
  }

  int? _vehicleIdFromResponse(Map<String, dynamic> response) {
    final direct = int.tryParse('${_mapValue(response, 'id') ?? ''}');
    if (direct != null && direct > 0 && _mapValue(response, 'vehicleNumber') != null) {
      return direct;
    }
    final data = _mapValue(response, 'data');
    if (data is Map) {
      final nested = Map<String, dynamic>.from(data);
      final id = int.tryParse('${_mapValue(nested, 'id') ?? ''}');
      if (id != null && id > 0) return id;
      final vehicleId = int.tryParse('${_mapValue(nested, 'vehicleId') ?? ''}');
      if (vehicleId != null && vehicleId > 0) return vehicleId;
    }
    if (data is num && data > 0) return data.toInt();
    final parsed = int.tryParse(data?.toString() ?? '');
    if (parsed != null && parsed > 0) return parsed;
    return null;
  }

  Future<int?> _lookupVehicleId({
    required String userId,
    required String vehicleNumber,
  }) async {
    final result = await _repository.getVehiclesByUserId(userId: userId);
    if (result is DataFailed<Map<String, dynamic>> || result.data == null) {
      return null;
    }
    final data = _mapValue(result.data!, 'data');
    if (data is! List) return null;
    int? match;
    for (final item in data.whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      final number = _mapValue(row, 'vehicleNumber')?.toString().trim() ?? '';
      if (number.toLowerCase() != vehicleNumber.toLowerCase()) continue;
      final id = int.tryParse('${_mapValue(row, 'id') ?? ''}');
      if (id == null) continue;
      if (match == null || id > match) match = id;
    }
    return match;
  }

  String _rateText(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = _mapValue(row, key)?.toString().trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
    }
    return '';
  }

  String _rateNumber(Map<String, dynamic> row, List<String> keys) {
    final text = _rateText(row, keys);
    final parsed = double.tryParse(text);
    if (parsed == null) return text;
    return parsed == parsed.roundToDouble()
        ? parsed.toInt().toString()
        : parsed.toString();
  }

  double _rateValue(String text) => double.tryParse(text.trim()) ?? 0;

  String _rateDecimal(String text) {
    final value = double.tryParse(text.trim());
    if (value == null) return '0.00';
    return value.toStringAsFixed(2);
  }

  bool _isPositiveNumber(String value) {
    final number = double.tryParse(value.trim());
    return number != null && number > 0;
  }

  Future<String?> _getUserId() async {
    final savedUserId = await SharedPrefHelper.getString(SharedPrefs.userId);
    if (savedUserId != null && savedUserId.trim().isNotEmpty) {
      return savedUserId.trim();
    }

    final token = await SharedPrefHelper.getString(SharedPrefs.accessToken);
    if (token == null) return null;
    final parts = token.split('.');
    if (parts.length != 3) return null;

    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload is! Map<String, dynamic>) return null;
    final userId =
        payload['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ??
        payload['nameid'] ??
        payload['sub'] ??
        payload['userId'] ??
        payload['id'];
    return userId?.toString();
  }

  @override
  void dispose() {
    vehicleNumberController.dispose();
    capacityController.dispose();
    baseLocationController.dispose();
    rcNumberController.dispose();
    operatingPincodeController.dispose();
    insuranceExpiryController.dispose();
    permitExpiryController.dispose();
    remarksController.dispose();
    vehicleCategoryController.dispose();
    containerLengthController.dispose();
    maxWeightController.dispose();
    baseKmController.dispose();
    baseFareController.dispose();
    perKmRateController.dispose();
    ptlLoadController.dispose();
    ptlRateController.dispose();
    ownerMarginController.dispose();
    super.dispose();
  }
}
