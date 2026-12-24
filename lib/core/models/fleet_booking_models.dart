enum BookingStatus {
  pending,
  confirmed,
  accepted,
  assigned,
  rebook,
  pickup,
  ongoing,
  completed,
  cancelled,
  rejected;

  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.accepted:
        return 'Accepted';
      case BookingStatus.assigned:
        return 'Assigned';
      case BookingStatus.rebook:
        return 'ReBook';
      case BookingStatus.pickup:
        return 'Pickup';
      case BookingStatus.ongoing:
        return 'Ongoing';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.rejected:
        return 'Rejected';
    }
  }

  bool get isActive =>
      this == BookingStatus.confirmed ||
      this == BookingStatus.accepted ||
      this == BookingStatus.assigned ||
      this == BookingStatus.pickup ||
      this == BookingStatus.ongoing;

  bool get canCancel =>
      this == BookingStatus.pending ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.accepted ||
      this == BookingStatus.assigned;
}

class FleetVehicle {
  final String id;
  final String plate;
  final String type;
  final String body;
  final String capacity;
  final String baseLocation;
  final String rcNumber;
  final String status;
  final String? assignedDriverId;
  final String rcFrontDoc;
  final String rcBackDoc;
  final String insuranceDoc;
  final bool ownedByDriver;

  const FleetVehicle({
    required this.id,
    required this.plate,
    required this.type,
    required this.body,
    required this.capacity,
    required this.baseLocation,
    this.rcNumber = '',
    this.status = 'AVAILABLE',
    this.assignedDriverId,
    this.rcFrontDoc = 'RC Front',
    this.rcBackDoc = 'RC Back',
    this.insuranceDoc = 'Insurance',
    this.ownedByDriver = false,
  });

  String get displayName => '$plate • $type';

  FleetVehicle copyWith({
    String? plate,
    String? type,
    String? body,
    String? capacity,
    String? baseLocation,
    String? rcNumber,
    String? status,
    String? assignedDriverId,
    bool clearDriver = false,
    bool? ownedByDriver,
  }) {
    return FleetVehicle(
      id: id,
      plate: plate ?? this.plate,
      type: type ?? this.type,
      body: body ?? this.body,
      capacity: capacity ?? this.capacity,
      baseLocation: baseLocation ?? this.baseLocation,
      rcNumber: rcNumber ?? this.rcNumber,
      status: status ?? this.status,
      assignedDriverId: clearDriver
          ? null
          : (assignedDriverId ?? this.assignedDriverId),
      rcFrontDoc: rcFrontDoc,
      rcBackDoc: rcBackDoc,
      insuranceDoc: insuranceDoc,
      ownedByDriver: ownedByDriver ?? this.ownedByDriver,
    );
  }
}

class FleetDriver {
  final String id;
  final String name;
  final String phone;
  final String license;
  final String aadhaar;
  final double rating;
  final String status;
  final String? assignedVehicleId;
  final String dlDoc;
  final String aadhaarDoc;

  const FleetDriver({
    required this.id,
    required this.name,
    required this.phone,
    required this.license,
    this.aadhaar = '',
    this.rating = 4.7,
    this.status = 'AVAILABLE',
    this.assignedVehicleId,
    this.dlDoc = 'Driving License',
    this.aadhaarDoc = 'Aadhaar',
  });

  FleetDriver copyWith({
    String? name,
    String? phone,
    String? license,
    String? aadhaar,
    double? rating,
    String? status,
    String? assignedVehicleId,
    bool clearVehicle = false,
  }) {
    return FleetDriver(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      license: license ?? this.license,
      aadhaar: aadhaar ?? this.aadhaar,
      rating: rating ?? this.rating,
      status: status ?? this.status,
      assignedVehicleId: clearVehicle
          ? null
          : (assignedVehicleId ?? this.assignedVehicleId),
      dlDoc: dlDoc,
      aadhaarDoc: aadhaarDoc,
    );
  }
}

class AppBooking {
  final String id;
  final String pickup;
  final String drop;
  final String date;
  final String vehicleType;
  final String price;
  final String distance;
  final String duration;
  final String customerName;
  final String customerPhone;
  final String material;
  final String weight;
  final BookingStatus status;
  final String? driverId;
  final String? vehicleId;
  final String? driverName;
  final String? vehicleLabel;
  final String createdAt;
  final String? cancelReason;
  final List<String> timeline;

  const AppBooking({
    required this.id,
    required this.pickup,
    required this.drop,
    required this.date,
    required this.vehicleType,
    required this.price,
    required this.customerName,
    this.customerPhone = '+91 98765 43210',
    this.distance = '250 km',
    this.duration = '4.5 hrs',
    this.material = 'General cargo',
    this.weight = '1.5 Ton',
    this.status = BookingStatus.pending,
    this.driverId,
    this.vehicleId,
    this.driverName,
    this.vehicleLabel,
    this.createdAt = '',
    this.cancelReason,
    this.timeline = const [],
  });

  factory AppBooking.fromApi(Map<String, dynamic> json) {
    dynamic valueFor(String key) {
      for (final entry in json.entries) {
        if (entry.key.toLowerCase() == key.toLowerCase()) {
          return entry.value;
        }
      }
      return null;
    }

    String text(String key, {String fallback = ''}) {
      final value = valueFor(key);
      return value == null || value.toString().trim().isEmpty
          ? fallback
          : value.toString().trim();
    }

    bool? boolean(String key) {
      final value = valueFor(key);
      if (value is bool) return value;
      if (value is String) {
        if (value.toLowerCase() == 'true') return true;
        if (value.toLowerCase() == 'false') return false;
      }
      return null;
    }

    final createdAt = text('CreatedAt');
    final createdDate = DateTime.tryParse(createdAt);
    final vehicleNumber = text('VehicleNo');
    final vehicleId = text('VehicleId');
    final loadInTons = text('LoadInTons');
    final isCompleted = boolean('IsCompleted') == true;
    final isConfirmed = boolean('IsBookingConfirm') == true;
    final isActive = boolean('IsActive');
    final apiStatus = text(
      'BookingStatus',
      fallback: text('Status'),
    ).toLowerCase();
    final status = isCompleted
        ? BookingStatus.completed
        : apiStatus == 'accepted'
        ? BookingStatus.accepted
        : apiStatus == 'rebook'
        ? BookingStatus.rebook
        : isConfirmed
        ? BookingStatus.confirmed
        : isActive == false
        ? BookingStatus.cancelled
        : BookingStatus.pending;

    return AppBooking(
      id: text('Id', fallback: text('BookingId', fallback: 'Unknown')),
      pickup: text('PickupLocation', fallback: 'Pickup unavailable'),
      drop: text('DropLocation', fallback: 'Drop unavailable'),
      date: createdDate == null
          ? createdAt
          : '${createdDate.day}/${createdDate.month}/${createdDate.year}',
      vehicleType: vehicleNumber.isNotEmpty
          ? vehicleNumber
          : text('VehicleType', fallback: 'Vehicle pending'),
      price: text('Price', fallback: 'Fare pending'),
      customerName: text('Name', fallback: 'Customer'),
      customerPhone: text('Mobile'),
      material: text('commodity', fallback: 'General cargo'),
      weight: loadInTons.isEmpty ? 'Not specified' : '$loadInTons Ton',
      status: status,
      driverId: text('DriverId').isEmpty ? null : text('DriverId'),
      vehicleId: vehicleId.isEmpty ? null : vehicleId,
      driverName: text('DriverName').isEmpty ? null : text('DriverName'),
      vehicleLabel: vehicleNumber.isEmpty ? null : vehicleNumber,
      createdAt: createdAt,
      timeline: createdAt.isEmpty ? const [] : ['Booking created $createdAt'],
    );
  }

  String get route => '$pickup → $drop';

  AppBooking copyWith({
    BookingStatus? status,
    String? driverId,
    String? vehicleId,
    String? driverName,
    String? vehicleLabel,
    String? cancelReason,
    List<String>? timeline,
  }) {
    return AppBooking(
      id: id,
      pickup: pickup,
      drop: drop,
      date: date,
      vehicleType: vehicleType,
      price: price,
      distance: distance,
      duration: duration,
      customerName: customerName,
      customerPhone: customerPhone,
      material: material,
      weight: weight,
      status: status ?? this.status,
      driverId: driverId ?? this.driverId,
      vehicleId: vehicleId ?? this.vehicleId,
      driverName: driverName ?? this.driverName,
      vehicleLabel: vehicleLabel ?? this.vehicleLabel,
      createdAt: createdAt,
      cancelReason: cancelReason ?? this.cancelReason,
      timeline: timeline ?? this.timeline,
    );
  }
}

class AppNotice {
  final String id;
  final String title;
  final String body;
  final String time;
  final String audience;
  final String? bookingId;
  final bool read;

  const AppNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.audience,
    this.bookingId,
    this.read = false,
  });

  AppNotice copyWith({bool? read}) {
    return AppNotice(
      id: id,
      title: title,
      body: body,
      time: time,
      audience: audience,
      bookingId: bookingId,
      read: read ?? this.read,
    );
  }
}
