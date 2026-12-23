import 'package:flutter_test/flutter_test.dart';

import 'package:daakbee/core/models/fleet_booking_models.dart';

void main() {
  test('maps booking API fields into a pending booking', () {
    final booking = AppBooking.fromApi({
      'Id': 1005,
      'Name': 'vijya',
      'Mobile': '6393274149',
      'VehicleNo': null,
      'DriverName': null,
      'PickupLocation': 'noida',
      'DropLocation': 'Gorakhpur',
      'IsActive': true,
      'IsCompleted': false,
      'CreatedAt': '2026-11-30T20:20:54.103',
      'LoadInTons': 10,
      'IsBookingConfirm': null,
      'VehicleId': 1,
      'commodity': 'testing',
    });

    expect(booking.id, '1005');
    expect(booking.customerName, 'vijya');
    expect(booking.customerPhone, '6393274149');
    expect(booking.route, 'noida → Gorakhpur');
    expect(booking.vehicleId, '1');
    expect(booking.material, 'testing');
    expect(booking.weight, '10 Ton');
    expect(booking.status, BookingStatus.pending);
  });

  test('maps confirmation and completion flags to booking status', () {
    final confirmed = AppBooking.fromApi({
      'IsActive': true,
      'IsBookingConfirm': true,
      'IsCompleted': false,
    });
    final completed = AppBooking.fromApi({
      'IsActive': true,
      'IsBookingConfirm': true,
      'IsCompleted': true,
    });

    expect(confirmed.status, BookingStatus.confirmed);
    expect(completed.status, BookingStatus.completed);
  });

  test('maps accepted and rebook API statuses', () {
    final accepted = AppBooking.fromApi({
      'BookingId': 1005,
      'BookingStatus': 'Accepted',
    });
    final rebook = AppBooking.fromApi({
      'BookingId': 1006,
      'BookingStatus': 'ReBook',
    });

    expect(accepted.id, '1005');
    expect(accepted.status, BookingStatus.accepted);
    expect(rebook.id, '1006');
    expect(rebook.status, BookingStatus.rebook);
  });
}
