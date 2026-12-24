import 'package:flutter/foundation.dart';

import '../models/fleet_booking_models.dart';
import '../repository/app_repository.dart';
import '../utils/data_state.dart';

class AppBookingStore extends ChangeNotifier {
  AppBookingStore({required AppRepository repository})
    : _repository = repository {
    _seed();
  }

  final AppRepository _repository;
  final List<AppBooking> _bookings = [];
  final List<FleetVehicle> _vehicles = [];
  final List<FleetDriver> _drivers = [];
  final List<AppNotice> _notices = [];
  int _bookingSeq = 9100;
  int _vehicleSeq = 20;
  int _driverSeq = 20;
  int _noticeSeq = 40;
  bool hydrating = false;
  String? lastError;

  List<AppBooking> get bookings => List.unmodifiable(_bookings);
  List<FleetVehicle> get vehicles => List.unmodifiable(_vehicles);
  List<FleetDriver> get drivers => List.unmodifiable(_drivers);
  List<AppNotice> get notices => List.unmodifiable(_notices);

  List<FleetVehicle> get fleetVehicles =>
      _vehicles.where((v) => !v.ownedByDriver).toList();
  List<FleetVehicle> get driverOwnedVehicles =>
      _vehicles.where((v) => v.ownedByDriver).toList();

  int get inTransitCount =>
      _vehicles.where((v) => v.status == 'IN-TRANSIT').length;
  int get availableVehicleCount =>
      _vehicles.where((v) => v.status == 'AVAILABLE').length;
  int get maintenanceCount =>
      _vehicles.where((v) => v.status == 'MAINTENANCE').length;

  double get completedRevenue {
    var total = 0;
    for (final b in _bookings.where(
      (b) => b.status == BookingStatus.completed,
    )) {
      total += _parseRupees(b.price);
    }
    return total.toDouble();
  }

  AppBooking? bookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  FleetVehicle? vehicleById(String? id) {
    if (id == null) return null;
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  FleetDriver? driverById(String? id) {
    if (id == null) return null;
    for (final d in _drivers) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<AppBooking> bookingsForStatus(BookingStatus status) =>
      _bookings.where((b) => b.status == status).toList();

  List<AppBooking> customerBookings() => _bookings;

  void replaceBookingsFromApi(List<AppBooking> bookings) {
    _bookings
      ..clear()
      ..addAll(bookings);
    notifyListeners();
  }

  List<AppBooking> driverInbox() => _bookings
      .where(
        (b) =>
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.accepted ||
            b.status == BookingStatus.rebook ||
            b.status == BookingStatus.assigned ||
            b.status == BookingStatus.pickup ||
            b.status == BookingStatus.ongoing,
      )
      .toList();

  List<AppNotice> noticesFor(String audience) => _notices
      .where((n) => n.audience == 'all' || n.audience == audience)
      .toList();

  int unreadCount(String audience) =>
      noticesFor(audience).where((n) => !n.read).length;

  Future<void> simulateLoad() async {
    hydrating = true;
    lastError = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 350));
    hydrating = false;
    notifyListeners();
  }

  Future<AppBooking> createBooking({
    required String pickup,
    required String drop,
    required String date,
    required String vehicleType,
    required String price,
    required String customerName,
    String customerPhone = '+91 98765 43210',
    String distance = '250 km',
    String duration = '4.5 hrs',
    String material = 'General cargo',
    String weight = '1.5 Ton',
  }) async {
    hydrating = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 450));
    _bookingSeq++;
    final id = 'BK-$_bookingSeq';
    final booking = AppBooking(
      id: id,
      pickup: pickup,
      drop: drop,
      date: date.isEmpty ? _today() : date,
      vehicleType: vehicleType.isEmpty ? 'Tata Ace' : vehicleType,
      price: price,
      customerName: customerName,
      customerPhone: customerPhone,
      distance: distance,
      duration: duration,
      material: material,
      weight: weight,
      status: BookingStatus.pending,
      createdAt: _nowLabel(),
      timeline: ['Booking placed by $customerName'],
    );
    _bookings.insert(0, booking);
    _pushNotice(
      title: 'New booking $id',
      body: '$pickup → $drop • $price',
      audience: 'fleet',
      bookingId: id,
    );
    _pushNotice(
      title: 'New load nearby',
      body: '$pickup → $drop is waiting for a driver',
      audience: 'driver',
      bookingId: id,
    );
    _pushNotice(
      title: 'Booking requested',
      body: 'We sent $id to nearby fleet owners and drivers',
      audience: 'customer',
      bookingId: id,
    );
    hydrating = false;
    notifyListeners();
    return booking;
  }

  Future<void> confirmBooking(String id) async {
    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.confirmed,
        timeline: [...b.timeline, 'Fleet owner confirmed the booking'],
      );
    });
    _pushNotice(
      title: 'Booking confirmed',
      body: '$id was confirmed by the fleet owner',
      audience: 'customer',
      bookingId: id,
    );
    _pushNotice(
      title: 'Assign a vehicle',
      body: 'Assign a driver and vehicle to $id',
      audience: 'fleet',
      bookingId: id,
    );
  }

  Future<void> assignBooking({
    required String bookingId,
    required String driverId,
    required String vehicleId,
  }) async {
    final driver = driverById(driverId);
    final vehicle = vehicleById(vehicleId);
    if (driver == null || vehicle == null) {
      lastError = 'Select both a driver and a vehicle';
      notifyListeners();
      return;
    }
    assignDriverToVehicle(driverId: driverId, vehicleId: vehicleId);
    await _mutate(bookingId, (b) {
      return b.copyWith(
        status: BookingStatus.assigned,
        driverId: driver.id,
        vehicleId: vehicle.id,
        driverName: driver.name,
        vehicleLabel: vehicle.displayName,
        timeline: [...b.timeline, 'Assigned ${driver.name} • ${vehicle.plate}'],
      );
    });
    _setVehicleStatus(vehicleId, 'ASSIGNED');
    _setDriverStatus(driverId, 'ASSIGNED');
    _pushNotice(
      title: 'Trip assigned',
      body: 'You were assigned $bookingId',
      audience: 'driver',
      bookingId: bookingId,
    );
    _pushNotice(
      title: 'Driver assigned',
      body: '${driver.name} will handle $bookingId',
      audience: 'customer',
      bookingId: bookingId,
    );
  }

  Future<void> driverAccept(
    String id, {
    String? driverId,
    String? vehicleId,
  }) async {
    final bookingIndex = _bookings.indexWhere((booking) => booking.id == id);
    if (bookingIndex < 0) {
      throw StateError('Booking $id could not be found.');
    }

    final driver =
        driverById(driverId) ?? (_drivers.isNotEmpty ? _drivers.first : null);
    FleetVehicle? vehicle = vehicleById(vehicleId);
    if (vehicle == null && driverOwnedVehicles.isNotEmpty) {
      vehicle = driverOwnedVehicles.first;
    }
    if (vehicle == null && _vehicles.isNotEmpty) {
      vehicle = _vehicles.first;
    }

    final bookingId = int.tryParse(id);
    if (bookingId == null) {
      if (!id.startsWith('BK-')) {
        throw StateError('Booking $id does not have a valid numeric ID.');
      }
      await _mutate(id, (booking) {
        return booking.copyWith(
          status: BookingStatus.accepted,
          driverId: driver?.id ?? booking.driverId,
          vehicleId: vehicle?.id ?? booking.vehicleId,
          driverName: driver?.name ?? booking.driverName ?? 'Assigned driver',
          vehicleLabel: vehicle?.displayName ?? booking.vehicleLabel,
          timeline: [...booking.timeline, 'Driver accepted the booking'],
        );
      });
    } else {
      final statuses = _bookings.map((booking) {
        final serverBookingId = int.tryParse(booking.id);
        if (serverBookingId == null) {
          throw StateError(
            'Booking ${booking.id} does not have a valid numeric ID.',
          );
        }
        return {
          'bookingId': serverBookingId,
          'bookingStatus': booking.id == id ? 'Accepted' : 'ReBook',
        };
      }).toList();

      hydrating = true;
      lastError = null;
      notifyListeners();
      try {
        final result = await _repository.updateBookingStatus(
          data: {'bookings': statuses},
        );
        if (result is DataFailed<Map<String, dynamic>>) {
          throw StateError(result.error ?? 'Could not accept this booking.');
        }

        for (var i = 0; i < _bookings.length; i++) {
          final booking = _bookings[i];
          final isAccepted = booking.id == id;
          _bookings[i] = booking.copyWith(
            status: isAccepted ? BookingStatus.accepted : BookingStatus.rebook,
            driverId: isAccepted ? (driver?.id ?? booking.driverId) : null,
            vehicleId: isAccepted ? (vehicle?.id ?? booking.vehicleId) : null,
            driverName: isAccepted
                ? (driver?.name ?? booking.driverName ?? 'Assigned driver')
                : null,
            vehicleLabel: isAccepted
                ? (vehicle?.displayName ?? booking.vehicleLabel)
                : null,
            timeline: isAccepted
                ? [...booking.timeline, 'Driver accepted the booking']
                : booking.timeline,
          );
        }
      } finally {
        hydrating = false;
        notifyListeners();
      }
    }

    _pushNotice(
      title: 'Driver accepted',
      body: 'A driver accepted $id',
      audience: 'customer',
      bookingId: id,
    );
    _pushNotice(
      title: 'Booking accepted',
      body: 'Driver accepted $id',
      audience: 'fleet',
      bookingId: id,
    );
  }

  Future<void> driverReject(String id) async {
    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.rejected,
        timeline: [...b.timeline, 'Driver rejected the request'],
      );
    });
    _pushNotice(
      title: 'Request declined',
      body: 'A driver declined $id. We will match another driver.',
      audience: 'customer',
      bookingId: id,
    );
  }

  Future<void> markPickup(String id) async {
    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.pickup,
        timeline: [...b.timeline, 'Driver reached pickup'],
      );
    });
    final booking = bookingById(id);
    if (booking?.vehicleId != null) {
      _setVehicleStatus(booking!.vehicleId!, 'IN-TRANSIT');
    }
    _pushNotice(
      title: 'Driver at pickup',
      body: 'Your driver has reached the pickup point',
      audience: 'customer',
      bookingId: id,
    );
  }

  Future<void> startTrip(String id) async {
    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.ongoing,
        timeline: [...b.timeline, 'Trip started'],
      );
    });
    _pushNotice(
      title: 'Trip started',
      body: 'Your shipment $id is on the way',
      audience: 'customer',
      bookingId: id,
    );
  }

  Future<void> completeTrip(String id) async {
    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.completed,
        timeline: [...b.timeline, 'Trip completed'],
      );
    });
    final booking = bookingById(id);
    if (booking?.vehicleId != null) {
      _setVehicleStatus(booking!.vehicleId!, 'AVAILABLE');
    }
    if (booking?.driverId != null) {
      _setDriverStatus(booking!.driverId!, 'AVAILABLE');
    }
    _pushNotice(
      title: 'Trip completed',
      body: '$id was delivered successfully',
      audience: 'customer',
      bookingId: id,
    );
    _pushNotice(
      title: 'Earnings updated',
      body: '${booking?.price ?? ''} credited for $id',
      audience: 'driver',
      bookingId: id,
    );
    _pushNotice(
      title: 'Fleet trip completed',
      body: '$id completed • ${booking?.price ?? ''}',
      audience: 'fleet',
      bookingId: id,
    );
  }

  Future<void> cancelBooking(
    String id, {
    String reason = 'Cancelled by user',
  }) async {
    if (!_bookings.any((booking) => booking.id == id)) {
      throw StateError('Booking $id could not be found.');
    }

    final bookingId = int.tryParse(id);
    if (bookingId != null) {
      hydrating = true;
      notifyListeners();
      try {
        final result = await _repository.cancelBooking(
          bookingId: bookingId,
          remark: reason,
        );
        if (result is DataFailed<Map<String, dynamic>>) {
          throw StateError(result.error ?? 'Could not cancel this booking.');
        }
      } finally {
        hydrating = false;
        notifyListeners();
      }
    } else if (!id.startsWith('BK-')) {
      throw StateError('Booking $id does not have a valid numeric ID.');
    }

    await _mutate(id, (b) {
      return b.copyWith(
        status: BookingStatus.cancelled,
        cancelReason: reason,
        timeline: [...b.timeline, reason],
      );
    });
    _pushNotice(
      title: 'Booking cancelled',
      body: '$id • $reason',
      audience: 'all',
      bookingId: id,
    );
  }

  FleetVehicle addVehicle({
    required String plate,
    required String type,
    required String body,
    required String capacity,
    required String baseLocation,
    String rcNumber = '',
    bool ownedByDriver = false,
  }) {
    _vehicleSeq++;
    final vehicle = FleetVehicle(
      id: 'VH-$_vehicleSeq',
      plate: plate,
      type: type,
      body: body,
      capacity: capacity,
      baseLocation: baseLocation,
      rcNumber: rcNumber,
      ownedByDriver: ownedByDriver,
    );
    _vehicles.insert(0, vehicle);
    notifyListeners();
    return vehicle;
  }

  void updateVehicle(FleetVehicle vehicle) {
    final i = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (i < 0) return;
    _vehicles[i] = vehicle;
    notifyListeners();
  }

  void replaceDriverVehicles(List<FleetVehicle> vehicles) {
    _vehicles.removeWhere((vehicle) => vehicle.ownedByDriver);
    _vehicles.insertAll(0, vehicles);
    notifyListeners();
  }

  void deleteVehicle(String id) {
    _vehicles.removeWhere((v) => v.id == id);
    for (var i = 0; i < _drivers.length; i++) {
      if (_drivers[i].assignedVehicleId == id) {
        _drivers[i] = _drivers[i].copyWith(clearVehicle: true);
      }
    }
    notifyListeners();
  }

  FleetDriver addDriver({
    required String name,
    required String phone,
    required String license,
    String aadhaar = '',
  }) {
    _driverSeq++;
    final driver = FleetDriver(
      id: 'DR-$_driverSeq',
      name: name,
      phone: phone,
      license: license,
      aadhaar: aadhaar,
    );
    _drivers.insert(0, driver);
    notifyListeners();
    return driver;
  }

  void updateDriver(FleetDriver driver) {
    final i = _drivers.indexWhere((d) => d.id == driver.id);
    if (i < 0) return;
    _drivers[i] = driver;
    notifyListeners();
  }

  void deleteDriver(String id) {
    _drivers.removeWhere((d) => d.id == id);
    for (var i = 0; i < _vehicles.length; i++) {
      if (_vehicles[i].assignedDriverId == id) {
        _vehicles[i] = _vehicles[i].copyWith(clearDriver: true);
      }
    }
    notifyListeners();
  }

  void assignDriverToVehicle({
    required String driverId,
    required String vehicleId,
  }) {
    for (var i = 0; i < _vehicles.length; i++) {
      if (_vehicles[i].assignedDriverId == driverId) {
        _vehicles[i] = _vehicles[i].copyWith(clearDriver: true);
      }
    }
    for (var i = 0; i < _drivers.length; i++) {
      if (_drivers[i].assignedVehicleId == vehicleId) {
        _drivers[i] = _drivers[i].copyWith(clearVehicle: true);
      }
    }
    final vIndex = _vehicles.indexWhere((v) => v.id == vehicleId);
    final dIndex = _drivers.indexWhere((d) => d.id == driverId);
    if (vIndex >= 0) {
      _vehicles[vIndex] = _vehicles[vIndex].copyWith(
        assignedDriverId: driverId,
      );
    }
    if (dIndex >= 0) {
      _drivers[dIndex] = _drivers[dIndex].copyWith(
        assignedVehicleId: vehicleId,
      );
    }
    notifyListeners();
  }

  void markNoticeRead(String id) {
    final i = _notices.indexWhere((n) => n.id == id);
    if (i < 0) return;
    _notices[i] = _notices[i].copyWith(read: true);
    notifyListeners();
  }

  void markAllRead(String audience) {
    for (var i = 0; i < _notices.length; i++) {
      if (_notices[i].audience == audience || _notices[i].audience == 'all') {
        _notices[i] = _notices[i].copyWith(read: true);
      }
    }
    notifyListeners();
  }

  Future<void> _mutate(
    String id,
    AppBooking Function(AppBooking) update,
  ) async {
    hydrating = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 280));
    final i = _bookings.indexWhere((b) => b.id == id);
    if (i >= 0) {
      _bookings[i] = update(_bookings[i]);
    }
    hydrating = false;
    notifyListeners();
  }

  void _setVehicleStatus(String id, String status) {
    final i = _vehicles.indexWhere((v) => v.id == id);
    if (i < 0) return;
    _vehicles[i] = _vehicles[i].copyWith(status: status);
  }

  void _setDriverStatus(String id, String status) {
    final i = _drivers.indexWhere((d) => d.id == id);
    if (i < 0) return;
    _drivers[i] = _drivers[i].copyWith(status: status);
  }

  void _pushNotice({
    required String title,
    required String body,
    required String audience,
    String? bookingId,
  }) {
    _noticeSeq++;
    _notices.insert(
      0,
      AppNotice(
        id: 'NT-$_noticeSeq',
        title: title,
        body: body,
        time: _nowLabel(),
        audience: audience,
        bookingId: bookingId,
      ),
    );
  }

  int _parseRupees(String price) {
    final digits = price.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  String _today() {
    final n = DateTime.now();
    return '${n.day.toString().padLeft(2, '0')} ${_month(n.month)} ${n.year}';
  }

  String _nowLabel() {
    final n = DateTime.now();
    final h = n.hour > 12 ? n.hour - 12 : (n.hour == 0 ? 12 : n.hour);
    final m = n.minute.toString().padLeft(2, '0');
    final ap = n.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }

  String _month(int m) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[m - 1];
  }

  void _seed() {
    _drivers.addAll(const [
      FleetDriver(
        id: 'DR-1',
        name: 'Rajesh Kumar',
        phone: '+91 98201 11111',
        license: 'MH0120230012345',
        aadhaar: 'XXXX XXXX 2211',
        rating: 4.8,
        assignedVehicleId: 'VH-1',
      ),
      FleetDriver(
        id: 'DR-2',
        name: 'Amit Singh',
        phone: '+91 98201 22222',
        license: 'DL0420220099887',
        aadhaar: 'XXXX XXXX 3344',
        rating: 4.6,
        assignedVehicleId: 'VH-2',
      ),
      FleetDriver(
        id: 'DR-3',
        name: 'Sunil Yadav',
        phone: '+91 98201 33333',
        license: 'RJ1420210054321',
        aadhaar: 'XXXX XXXX 5566',
        rating: 4.9,
        status: 'IN-TRANSIT',
        assignedVehicleId: 'VH-3',
      ),
    ]);
    _vehicles.addAll(const [
      FleetVehicle(
        id: 'VH-1',
        plate: 'MH-12-AB-5678',
        type: 'Tata Ace',
        body: 'Open',
        capacity: '1.5 Ton',
        baseLocation: 'Pune, Maharashtra',
        rcNumber: 'MHRC5678',
        assignedDriverId: 'DR-1',
      ),
      FleetVehicle(
        id: 'VH-2',
        plate: 'KA-01-CD-1234',
        type: 'Pickup',
        body: 'Open',
        capacity: '1.5 Ton',
        baseLocation: 'Bengaluru, Karnataka',
        rcNumber: 'KARC1234',
        assignedDriverId: 'DR-2',
      ),
      FleetVehicle(
        id: 'VH-3',
        plate: 'DL-1M-AB-1234',
        type: 'Canter 14ft',
        body: 'Closed',
        capacity: '5 Ton',
        baseLocation: 'Delhi',
        rcNumber: 'DLRC1234',
        status: 'IN-TRANSIT',
        assignedDriverId: 'DR-3',
      ),
      FleetVehicle(
        id: 'VH-4',
        plate: 'GJ-05-EF-9090',
        type: 'Mini Truck',
        body: 'Container',
        capacity: '1 Ton',
        baseLocation: 'Ahmedabad, Gujarat',
        rcNumber: 'GJRC9090',
        status: 'MAINTENANCE',
      ),
      FleetVehicle(
        id: 'VH-5',
        plate: 'HR-26-DK-4411',
        type: 'Tata Ace',
        body: 'Open',
        capacity: '750 kg',
        baseLocation: 'Gurugram, Haryana',
        rcNumber: 'HRRC4411',
        ownedByDriver: true,
      ),
    ]);
    _bookings.addAll([
      AppBooking(
        id: 'BK-8901',
        pickup: 'Delhi',
        drop: 'Jaipur',
        date: '12 Aug 2026',
        vehicleType: 'Tata Ace',
        price: '₹4,500',
        customerName: 'Asha Mehta',
        status: BookingStatus.ongoing,
        driverId: 'DR-3',
        vehicleId: 'VH-3',
        driverName: 'Sunil Yadav',
        vehicleLabel: 'DL-1M-AB-1234 • Canter 14ft',
        createdAt: '10:20 AM',
        timeline: const [
          'Booking placed',
          'Fleet confirmed',
          'Driver assigned',
          'Trip started',
        ],
      ),
      AppBooking(
        id: 'BK-8811',
        pickup: 'Mumbai',
        drop: 'Pune',
        date: '08 Aug 2026',
        vehicleType: 'Pickup',
        price: '₹3,200',
        customerName: 'Asha Mehta',
        status: BookingStatus.completed,
        driverId: 'DR-1',
        vehicleId: 'VH-1',
        driverName: 'Rajesh Kumar',
        vehicleLabel: 'MH-12-AB-5678 • Tata Ace',
        createdAt: 'Yesterday',
        timeline: const ['Booking placed', 'Fleet confirmed', 'Trip completed'],
      ),
      AppBooking(
        id: 'BK-8702',
        pickup: 'Ahmedabad',
        drop: 'Surat',
        date: '04 Sep 2026',
        vehicleType: 'Canter',
        price: '₹7,200',
        customerName: 'Kiran Shah',
        status: BookingStatus.pending,
        createdAt: '08:15 AM',
        timeline: const ['Booking placed, waiting for confirmation'],
      ),
    ]);
    _notices.addAll(const [
      AppNotice(
        id: 'NT-1',
        title: 'Welcome to DaakBee',
        body:
            'Book, assign, and complete trips across customer, driver, and fleet roles.',
        time: 'Just now',
        audience: 'all',
        read: true,
      ),
    ]);
  }
}
