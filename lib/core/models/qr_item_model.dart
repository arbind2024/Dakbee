import 'package:flutter/material.dart';

enum ItemType { Vehicle, Gadget, Bag }

class OwnerInfo {
  final String name;
  final String? profileImage;
  final String? phoneNumber;

  OwnerInfo({
    required this.name,
    this.profileImage,
    this.phoneNumber,
  });

  static String maskPhone(String? raw) {
    if (raw == null) return '';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 6) return raw;
    final prefix = digits.substring(0, 2);
    final suffix = digits.substring(digits.length - 2);
    final middle =
        List<String>.filled(digits.length - prefix.length - suffix.length, 'X')
            .join();
    final result = '$prefix$middle$suffix';
    final buffer = StringBuffer();
    for (int i = 0; i < result.length; i++) {
      if (i > 0 && i % 5 == 0) buffer.write(' ');
      buffer.write(result[i]);
    }
    return buffer.toString();
  }

  String get maskedPhoneNumber => maskPhone(phoneNumber);
  String? get avatarUrl => profileImage;
}

class EmergencyContact {
  final String id;
  final String name;
  final String relationship;
  final String countryCode;
  final String mobileNumber;
  final String? alternateCountryCode;
  final String? alternateMobileNumber;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.countryCode,
    required this.mobileNumber,
    this.alternateCountryCode,
    this.alternateMobileNumber,
  });

  String get fullPhone => '$countryCode$mobileNumber';
  String get fullAlternatePhone =>
      alternateCountryCode != null && alternateMobileNumber != null
          ? '$alternateCountryCode$alternateMobileNumber'
          : '';

  String get maskedPhone => OwnerInfo.maskPhone(fullPhone);
  String get maskedAlternatePhone => OwnerInfo.maskPhone(fullAlternatePhone);
  String get relation => relationship;
  String get phone => fullPhone;

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      relationship:
          json['relationship']?.toString() ?? json['relation']?.toString() ?? '',
      countryCode: json['country_code']?.toString() ??
          json['countryCode']?.toString() ??
          '',
      mobileNumber: json['mobile_number']?.toString() ??
          json['mobileNumber']?.toString() ??
          json['phone']?.toString() ??
          '',
      alternateCountryCode: json['alternate_country_code']?.toString() ??
          json['alternateCountryCode']?.toString(),
      alternateMobileNumber: json['alternate_mobile_number']?.toString() ??
          json['alternateMobileNumber']?.toString(),
    );
  }
}

class MedicalInfo {
  final String bloodGroup;
  final String medicalCondition;
  final String allergies;

  MedicalInfo({
    required this.bloodGroup,
    required this.medicalCondition,
    required this.allergies,
  });

  factory MedicalInfo.fromJson(Map<String, dynamic> json) {
    final mcRaw = json['medical_condition'] ?? json['medicalCondition'];
    final alRaw = json['allergies'];

    String mcStr;
    if (mcRaw is List) {
      mcStr = mcRaw.map((e) => e.toString()).join(', ');
    } else {
      mcStr = mcRaw?.toString() ?? '';
    }

    String alStr;
    if (alRaw is List) {
      alStr = alRaw.map((e) => e.toString()).join(', ');
    } else {
      alStr = alRaw?.toString() ?? '';
    }

    return MedicalInfo(
      bloodGroup:
          json['blood_group']?.toString() ?? json['bloodGroup']?.toString() ?? '',
      medicalCondition: mcStr,
      allergies: alStr,
    );
  }

  List<String> get medicalConditions =>
      medicalCondition.isEmpty ? [] : [medicalCondition];

  List<String> get allergiesList =>
      allergies.isEmpty ? [] : [allergies];
}

class ScanEvent {
  final String id;
  final String scanReference;

  const ScanEvent({required this.id, required this.scanReference});

  factory ScanEvent.fromJson(Map<String, dynamic> json) {
    return ScanEvent(
      id: json['id']?.toString() ??
          json['scan_event_id']?.toString() ??
          json['scan_alert_id']?.toString() ??
          '',
      scanReference:
          json['scan_reference']?.toString() ?? json['scanReference']?.toString() ?? '',
    );
  }
}

class QrScanResult {
  final ItemType itemType;
  final String category;
  final String brand;
  final String model;
  final String color;
  final String assetType;
  final String? vehicleNumber;
  final String? serialNumber;
  final String? bagType;
  final String? description;
  final String? fuelType;
  final String? year;
  final String? pucExpiry;
  final String? insuranceExpiry;
  final String? drivingLicenseExpiry;
  final String? purchaseDate;
  final OwnerInfo owner;
  final MedicalInfo medicalInfo;
  final List<EmergencyContact> contacts;
  final ScanEvent? scanEvent;
  QrScanResult({
    required this.itemType,
    required this.category,
    required this.brand,
    required this.model,
    required this.color,
    required this.assetType,
    this.vehicleNumber,
    this.serialNumber,
    this.bagType,
    this.description,
    this.fuelType,
    this.year,
    this.pucExpiry,
    this.insuranceExpiry,
    this.drivingLicenseExpiry,
    this.purchaseDate,
    required this.owner,
    required this.medicalInfo,
    this.contacts = const [],
    this.scanEvent,
  });

     List<EmergencyContact> get emergencyContacts => contacts;

     String get verificationValue {
        switch (itemType) {
          case ItemType.Vehicle:
            final vn = vehicleNumber ?? assetType;
            final digits = vn.replaceAll(RegExp(r'[^0-9]'), '');
            if (digits.length >= 4) {
              return digits.substring(digits.length - 4);
        }
        return vn.length >= 4 ? vn.substring(vn.length - 4) : vn;
      case ItemType.Gadget:
      case ItemType.Bag:
        return color;
    }
  }

  String get verificationQuestion {
    switch (itemType) {
      case ItemType.Vehicle:
        return 'What are the last 4 digits of the vehicle number?';
      case ItemType.Gadget:
        return 'What is the color of this gadget?';
      case ItemType.Bag:
        return 'What is the color of this bag?';
    }
  }

  bool verifyAnswer(String answer) {
    switch (itemType) {
      case ItemType.Vehicle:
        return answer.trim() == verificationValue;
      case ItemType.Gadget:
      case ItemType.Bag:
        return answer.trim().toLowerCase() == verificationValue.toLowerCase();
    }
  }

  static ItemType parseItemType(dynamic raw) {
    if (raw is ItemType) return raw;
    final s = (raw ?? '').toString().toLowerCase().trim();
    switch (s) {
      case 'vehicle':
      case 'vehicles':
      case 'car':
      case '0':
        return ItemType.Vehicle;
      case 'gadget':
      case 'gadgets':
      case 'laptop':
      case 'electronics':
      case '1':
        return ItemType.Gadget;
      case 'bag':
      case 'bags':
      case 'luggage':
      case '2':
        return ItemType.Bag;
      default:
        return ItemType.Vehicle;
    }
  }

  factory QrScanResult.fromJson(dynamic rawJson) {
    Map<String, dynamic> data;
    if (rawJson is Map<String, dynamic>) {
      if (rawJson['data'] is Map<String, dynamic>) {
        data = rawJson['data'] as Map<String, dynamic>;
      } else {
        data = rawJson;
      }
    } else {
      data = {};
    }

    final ownerJson = data['owner'] is Map<String, dynamic>
        ? data['owner'] as Map<String, dynamic>
        : <String, dynamic>{};
    final medicalJson = data['medical_info'] ?? data['medicalInfo'];
    final medicalMap = medicalJson is Map<String, dynamic>
        ? medicalJson
        : <String, dynamic>{};

    final assetJson = data['asset'] ?? data['item'] ?? data['qr'];
    final assetMap = assetJson is Map<String, dynamic>
        ? assetJson
        : <String, dynamic>{};
    final categoryRaw = assetMap['category'] ?? data['category'];
    final itemType = parseItemType(categoryRaw);

    final detailsJson = assetMap['details'] ?? assetMap['detail'];
    final detailsMap = detailsJson is Map<String, dynamic>
        ? detailsJson
        : <String, dynamic>{};

    String pick(List<dynamic> values) {
      for (final v in values) {
        final s = v?.toString().trim() ?? '';
        if (s.isNotEmpty) return s;
      }
      return '';
    }

    String? pickOrNull(List<dynamic> values) {
      final s = pick(values);
      return s.isEmpty ? null : s;
    }

    final type = pick([detailsMap['type'], assetMap['type']]);
    final brand = pick([
      detailsMap['brand'],
      detailsMap['vehicle_brand'],
      detailsMap['vehicleBrand'],
      assetMap['brand'],
    ]);
    final model = pick([detailsMap['model'], assetMap['model']]);
    final color = pick([
      detailsMap['color'],
      detailsMap['vehicle_color'],
      detailsMap['vehicleColor'],
      detailsMap['bag_color'],
      detailsMap['bagColor'],
      assetMap['color'],
    ]);
    final serialNumber = pickOrNull([
      detailsMap['serial_number'],
      detailsMap['serialNumber'],
      assetMap['serial_number'],
      assetMap['serialNumber'],
    ]);
    final description = pickOrNull([
      detailsMap['description'],
      assetMap['description'],
    ]);
    final vehicleNumber = pickOrNull([
      detailsMap['vehicle_number'],
      detailsMap['vehicleNumber'],
      assetMap['vehicle_number'],
      assetMap['vehicleNumber'],
      if (itemType == ItemType.Vehicle) type,
    ]);
    final bagType = pickOrNull([
      detailsMap['bag_type'],
      detailsMap['bagType'],
      assetMap['bag_type'],
      assetMap['bagType'],
      if (itemType == ItemType.Bag) type,
    ]);
    final fuelType = pickOrNull([
      detailsMap['vehicle_fuel_type'],
      detailsMap['vehicleFuelType'],
      detailsMap['fuel_type'],
      detailsMap['fuelType'],
    ]);
    final year = pickOrNull([
      detailsMap['vehicle_year'],
      detailsMap['vehicleYear'],
      detailsMap['year'],
    ]);
    final pucExpiry = pickOrNull([
      detailsMap['puc_expiry'],
      detailsMap['pucExpiry'],
    ]);
    final insuranceExpiry = pickOrNull([
      detailsMap['insurance_expiry'],
      detailsMap['insuranceExpiry'],
    ]);
    final drivingLicenseExpiry = pickOrNull([
      detailsMap['driving_license_expiry'],
      detailsMap['drivingLicenseExpiry'],
    ]);
    final purchaseDate = pickOrNull([
      detailsMap['purchase_date'],
      detailsMap['purchaseDate'],
    ]);

    final contactsRaw = data['contacts'] ??
        data['emergency_contacts'] ??
        data['emergencyContacts'];
    final List<EmergencyContact> contacts = [];
    if (contactsRaw is List) {
      for (final e in contactsRaw) {
        if (e is Map<String, dynamic>) {
          contacts.add(EmergencyContact.fromJson(e));
        }
      }
    }

    final scanEventJson = data['scan_event'] ?? data['scanEvent'];
    ScanEvent? scanEvent;
    if (scanEventJson is Map<String, dynamic>) {
      scanEvent = ScanEvent.fromJson(scanEventJson);
    }
    if (scanEvent == null || scanEvent.id.isEmpty) {
      final scanEventId = data['scan_event_id']?.toString() ??
          data['scan_alert_id']?.toString() ??
          data['scanEventId']?.toString() ??
          data['scanAlertId']?.toString() ??
          '';
      if (scanEventId.isNotEmpty) {
        scanEvent = ScanEvent(
          id: scanEventId,
          scanReference: scanEvent?.scanReference ?? '',
        );
      }
    }

    final ownerName = pick([ownerJson['name']]);
    final owner = OwnerInfo(
      name: ownerName.isEmpty ? 'Unknown' : ownerName,
      profileImage: pickOrNull([
        ownerJson['profile_image'],
        ownerJson['profileImage'],
        ownerJson['avatar_url'],
        ownerJson['avatarUrl'],
      ]),
      phoneNumber: pickOrNull([
        ownerJson['mobile_number'],
        ownerJson['mobileNumber'],
        ownerJson['phone_number'],
        ownerJson['phoneNumber'],
        ownerJson['phone'],
      ]),
    );

    return QrScanResult(
      itemType: itemType,
      category: categoryRaw?.toString() ?? 'VEHICLE',
      brand: brand,
      model: model,
      color: color,
      assetType: type,
      vehicleNumber: vehicleNumber,
      serialNumber: serialNumber,
      bagType: bagType,
      description: description,
      fuelType: fuelType,
      year: year,
      pucExpiry: pucExpiry,
      insuranceExpiry: insuranceExpiry,
      drivingLicenseExpiry: drivingLicenseExpiry,
      purchaseDate: purchaseDate,
      owner: owner,
      medicalInfo: MedicalInfo.fromJson(medicalMap),
      contacts: contacts,
      scanEvent: scanEvent,
    );
  }
}

@Deprecated('Use QrScanResult instead. Alias kept for existing references.')
typedef QrItemModel = QrScanResult;
