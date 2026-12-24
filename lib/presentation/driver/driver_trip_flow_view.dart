import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/services/app_booking_store.dart';
import '../bookings/booking_details_view.dart';
import '../driver/pod_invoice_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/status_chip.dart';
import '../widgets/app/store_scope.dart';
import '../widgets/custom_widgets/custom_button.dart';

class DriverTripFlowView extends StatelessWidget {
  final String bookingId;

  const DriverTripFlowView({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final booking = store.bookingById(bookingId);
        if (booking == null) {
          return const Scaffold(
            body: EmptyStateView(
              icon: Icons.error_outline,
              title: 'Trip not found',
              message: 'Go back and pick another booking.',
            ),
          );
        }
        final step = switch (booking.status) {
          BookingStatus.accepted => 0,
          BookingStatus.assigned => 0,
          BookingStatus.pickup => 1,
          BookingStatus.ongoing => 2,
          BookingStatus.completed => 3,
          _ => 0,
        };
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: Text('Trip ${booking.id}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      booking.route,
                      style: AppTextStyles.boldText(
                        fontSize: 18,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                  ),
                  BookingStatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 16),
              _Step(title: 'Pickup', done: step >= 1, active: step == 0),
              _Step(title: 'Start trip', done: step >= 2, active: step == 1),
              _Step(title: 'Complete trip', done: step >= 3, active: step == 2),
              const SizedBox(height: 16),
              Text(
                'Customer: ${booking.customerName}\n${booking.customerPhone}',
                style: AppTextStyles.regularText(
                  fontSize: 14,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              if (store.hydrating)
                const LoadingStateView(label: 'Updating trip...'),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (booking.status == BookingStatus.accepted ||
                      booking.status == BookingStatus.assigned)
                    CustomButton(
                      label: 'Arrived at pickup',
                      btnColor: ColorConstants.dootxOrange,
                      borderRadius: 12,
                      onTap: () => store.markPickup(booking.id),
                    ),
                  if (booking.status == BookingStatus.pickup)
                    CustomButton(
                      label: 'Start trip',
                      btnColor: ColorConstants.dootxOrange,
                      borderRadius: 12,
                      onTap: () => store.startTrip(booking.id),
                    ),
                  if (booking.status == BookingStatus.ongoing)
                    CustomButton(
                      label: 'Complete trip',
                      btnColor: ColorConstants.dootxBrown,
                      borderRadius: 12,
                      onTap: () async {
                        await store.completeTrip(booking.id);
                        RoutingHelper.pushToScreen(
                          screen: PodInvoiceView(
                            tripId: booking.id,
                            pickup: booking.pickup,
                            drop: booking.drop,
                            price: booking.price,
                          ),
                        );
                      },
                    ),
                  if (booking.status == BookingStatus.completed)
                    CustomButton(
                      label: 'View booking',
                      btnColor: ColorConstants.dootxOrange,
                      borderRadius: 12,
                      onTap: () {
                        RoutingHelper.pushToScreen(
                          screen: BookingDetailsView(
                            bookingId: booking.id,
                            role: UserRole.driver,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Step extends StatelessWidget {
  final String title;
  final bool done;
  final bool active;

  const _Step({required this.title, required this.done, required this.active});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? ColorConstants.dootxOrange
                : ColorConstants.dootxBorderGray,
          ),
        ),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: done
                  ? ColorConstants.dootxSuccess
                  : ColorConstants.dootxMutedGray,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: AppTextStyles.boldText(
                fontSize: 15,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerDetailsView extends StatelessWidget {
  final String bookingId;

  const CustomerDetailsView({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final booking = injector<AppBookingStore>().bookingById(bookingId);
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        foregroundColor: ColorConstants.dootxDarkText,
        title: const Text('Customer details'),
      ),
      body: booking == null
          ? const EmptyStateView(
              icon: Icons.person_off_outlined,
              title: 'Customer not found',
              message: 'Open this trip from your bookings list.',
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: ColorConstants.dootxFieldBg,
                  child: Text(
                    booking.customerName[0],
                    style: AppTextStyles.boldText(fontSize: 24),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  booking.customerName,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.boldText(
                    fontSize: 22,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  tileColor: ColorConstants.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.call_outlined),
                  title: Text(booking.customerPhone),
                  subtitle: const Text('Tap to call (demo)'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: ColorConstants.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.place_outlined),
                  title: Text(booking.pickup),
                  subtitle: const Text('Pickup'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: ColorConstants.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(booking.drop),
                  subtitle: const Text('Drop'),
                ),
              ],
            ),
    );
  }
}
