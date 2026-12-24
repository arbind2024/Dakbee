import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/services/app_booking_store.dart';
import '../widgets/app/store_scope.dart';

class AssignBookingView extends StatefulWidget {
  final String bookingId;

  const AssignBookingView({super.key, required this.bookingId});

  @override
  State<AssignBookingView> createState() => _AssignBookingViewState();
}

class _AssignBookingViewState extends State<AssignBookingView> {
  String? driverId;
  String? vehicleId;
  bool saving = false;

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: const Text('Assign driver & vehicle'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Drivers',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              ...store.drivers.map(
                (d) => ListTile(
                  selected: driverId == d.id,
                  onTap: () => setState(() => driverId = d.id),
                  title: Text(d.name),
                  subtitle: Text(
                    '${d.status} • ${d.phone}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    driverId == d.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: ColorConstants.dootxOrange,
                  ),
                  tileColor: ColorConstants.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Vehicles',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              ...store.fleetVehicles.map(
                (v) => ListTile(
                  selected: vehicleId == v.id,
                  onTap: () => setState(() => vehicleId = v.id),
                  title: Text(v.plate),
                  subtitle: Text(
                    '${v.type} • ${v.status}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    vehicleId == v.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: ColorConstants.dootxOrange,
                  ),
                  tileColor: ColorConstants.white,
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (driverId == null || vehicleId == null) {
                          AppHelper.showSnackBar(
                            message: 'Select a driver and a vehicle',
                            isError: true,
                          );
                          return;
                        }
                        setState(() => saving = true);
                        await injector<AppBookingStore>().assignBooking(
                          bookingId: widget.bookingId,
                          driverId: driverId!,
                          vehicleId: vehicleId!,
                        );
                        if (mounted) RoutingHelper.pop();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.dootxOrange,
                  foregroundColor: ColorConstants.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(saving ? 'Assigning...' : 'Assign to booking'),
              ),
            ),
          ),
        );
      },
    );
  }
}
