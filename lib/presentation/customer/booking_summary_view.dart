import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/utils/data_state.dart';
import '../bookings/booking_details_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/registration_app_bar.dart';

class BookingSummaryView extends StatefulWidget {
  final String pickup;
  final String drop;
  final String date;
  final TruckListing truck;
  final String customerName;

  const BookingSummaryView({
    super.key,
    required this.pickup,
    required this.drop,
    required this.truck,
    this.date = '',
    this.customerName = 'Customer',
  });

  @override
  State<BookingSummaryView> createState() => _BookingSummaryViewState();
}

class _BookingSummaryViewState extends State<BookingSummaryView> {
  bool confirming = false;
  String? errorMessage;

  Future<void> _confirm() async {
    setState(() {
      confirming = true;
      errorMessage = null;
    });
    try {
      final savedName = (await AuthSessionHelper.getUserName()).trim();
      final name = savedName.isNotEmpty
          ? savedName
          : widget.customerName.trim();
      final mobile = (await AuthSessionHelper.getMobileNumber()).trim();
      final token = await SharedPrefHelper.getString(SharedPrefs.accessToken);
      final userId = await SharedPrefHelper.getString(SharedPrefs.userId);
      final createdBy = int.tryParse(userId ?? '');
      final missingDetails = <String>[
        if (name.isEmpty) 'name',
        if (mobile.isEmpty) 'mobile number',
        if (token == null || token.isEmpty) 'access token',
      ];
      if (missingDetails.isNotEmpty) {
        throw StateError(
          'Missing account details: ${missingDetails.join(', ')}. '
          'Please sign in again.',
        );
      }
      if (createdBy == null) {
        throw StateError('Your account ID is invalid. Please sign in again.');
      }

      final pickupLocations = await locationFromAddress(widget.pickup);
      final dropLocations = await locationFromAddress(widget.drop);
      if (pickupLocations.isEmpty || dropLocations.isEmpty) {
        throw StateError('Could not resolve pickup and drop coordinates.');
      }

      final capacity = widget.truck.capacity.toLowerCase();
      final weightMatch = RegExp(r'\d+(?:\.\d+)?').firstMatch(capacity);
      final capacityValue = double.tryParse(weightMatch?.group(0) ?? '');
      if (capacityValue == null) {
        throw StateError('Could not determine the selected vehicle capacity.');
      }
      final loadInTons = capacity.contains('kg')
          ? capacityValue / 1000
          : capacityValue;

      final bookingResult = await injector<AppRepository>().addBooking(
        data: {
          'name': name,
          'mobile': mobile,
          'VehicleId': widget.truck.vehicleId ?? '',
          'commodity': 'General cargo',
          'token': token,
          'pickupLocation': widget.pickup,
          'pickupLat': pickupLocations.first.latitude.toString(),
          'pickupLong': pickupLocations.first.longitude.toString(),
          'dropLocation': widget.drop,
          'dropLat': dropLocations.first.latitude.toString(),
          'dropLong': dropLocations.first.longitude.toString(),
          'loadInTons': loadInTons,
          'createdBy': createdBy,
        },
      );
      if (bookingResult is DataFailed<Map<String, dynamic>>) {
        throw StateError(
          bookingResult.error ?? 'Could not confirm this booking.',
        );
      }
      final response = bookingResult.data;
      if (response == null || response['status'] == false) {
        final message = response?['message']?.toString();
        throw StateError(
          message?.isNotEmpty == true
              ? message!
              : 'Could not confirm this booking.',
        );
      }

      final booking = await injector<AppBookingStore>().createBooking(
        pickup: widget.pickup,
        drop: widget.drop,
        date: widget.date,
        vehicleType: widget.truck.name,
        price: widget.truck.price,
        customerName: name,
        customerPhone: mobile,
        weight: widget.truck.capacity,
        material: 'General cargo',
      );
      if (!mounted) return;
      RoutingHelper.pushToScreen(
        screen: BookingDetailsView(
          bookingId: booking.id,
          role: UserRole.customer,
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => errorMessage = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final truck = widget.truck;
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: const RegistrationAppBar(showHelp: false, showNotification: true),
      body: ListView(
        padding: const EdgeInsets.all(Dimensions.px20),
        children: [
          Text(
            'Booking summary',
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px24,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.pickup} → ${widget.drop}',
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px14,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _row('Vehicle', truck.name),
                if (truck.vehicleNumber.isNotEmpty)
                  _row('Vehicle number', truck.vehicleNumber),
                _row('Driver (suggested)', truck.driver),
                _row('Capacity', truck.capacity),
                _row('ETA', truck.eta),
                _row('Distance', truck.distance),
                _row('Date', widget.date.isEmpty ? 'Today' : widget.date),
                const Divider(),
                _row('Rate', truck.price, bold: true),
              ],
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.persianRed,
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'The fleet owner will confirm this request and assign a driver and vehicle. You can track status from Bookings.',
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px13,
              color: ColorConstants.dootxTextGray,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: CustomButton(
            label: confirming ? 'Confirming...' : 'Confirm booking',
            btnColor: ColorConstants.dootxOrange,
            borderRadius: Dimensions.px12,
            height: Dimensions.px52,
            isEnabled: !confirming,
            onTap: confirming ? null : _confirm,
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
          Flexible(
            child: Text(
              v,
              overflow: TextOverflow.ellipsis,
              style: bold
                  ? AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.dootxDarkText,
                    )
                  : AppTextStyles.mediumText(
                      fontSize: Dimensions.px13,
                      color: ColorConstants.dootxDarkText,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
