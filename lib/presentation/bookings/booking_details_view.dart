import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/services/app_booking_store.dart';
import '../customer/live_tracking_view.dart';
import '../driver/driver_trip_flow_view.dart';
import '../fleet_owner/assign_booking_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/status_chip.dart';
import '../widgets/app/store_scope.dart';
import '../widgets/custom_widgets/custom_button.dart';

class BookingDetailsView extends StatelessWidget {
  final String bookingId;
  final UserRole role;

  const BookingDetailsView({
    super.key,
    required this.bookingId,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final booking = store.bookingById(bookingId);
        if (booking == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: ColorConstants.white,
              foregroundColor: ColorConstants.dootxDarkText,
              title: const Text('Booking'),
            ),
            body: const EmptyStateView(
              icon: Icons.search_off,
              title: 'Booking not found',
              message: 'This booking may have been removed.',
            ),
          );
        }
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            elevation: 0,
            foregroundColor: ColorConstants.dootxDarkText,
            title: Text(
              booking.id,
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px16,
                color: ColorConstants.dootxDarkText,
              ),
            ),
            actions: [
              if (booking.status.isActive)
                IconButton(
                  onPressed: () {
                    RoutingHelper.pushToScreen(
                      screen: LiveTrackingView(
                        pickup: booking.pickup,
                        drop: booking.drop,
                        loadId: booking.id,
                        driverName: booking.driverName ?? 'Awaiting driver',
                        vehicle: booking.vehicleLabel ?? booking.vehicleType,
                        isDriverMode: role == UserRole.driver,
                      ),
                    );
                  },
                  icon: const Icon(Icons.gps_fixed),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(Dimensions.px20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      booking.route,
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px18,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                  ),
                  BookingStatusChip(status: booking.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${booking.date} • ${booking.distance} • ${booking.duration}',
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              const SizedBox(height: 16),
              _InfoCard(
                children: [
                  _kv('Vehicle type', booking.vehicleType),
                  _kv('Material', booking.material),
                  _kv('Weight', booking.weight),
                  _kv('Fare', booking.price),
                ],
              ),
              const SizedBox(height: 12),
              _InfoCard(
                children: [
                  _kv('Customer', booking.customerName),
                  _kv('Phone', booking.customerPhone),
                  if (booking.driverName != null)
                    _kv('Driver', booking.driverName!),
                  if (booking.vehicleLabel != null)
                    _kv('Vehicle', booking.vehicleLabel!),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Timeline',
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px15,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              ...booking.timeline.map(
                (step) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Icon(
                          Icons.circle,
                          size: 8,
                          color: ColorConstants.dootxOrange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step,
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px13,
                            color: ColorConstants.dootxDarkText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (store.hydrating) const LoadingStateView(label: 'Updating...'),
              const SizedBox(height: 80),
            ],
          ),
          bottomNavigationBar: _Actions(booking: booking, role: role),
        );
      },
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px12,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.mediumText(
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

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px14),
      ),
      child: Column(children: children),
    );
  }
}

class _Actions extends StatelessWidget {
  final AppBooking booking;
  final UserRole role;

  const _Actions({required this.booking, required this.role});

  AppBookingStore get store => injector<AppBookingStore>();

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[];
    if (role == UserRole.customer && booking.status.canCancel) {
      buttons.add(
        OutlinedButton(
          onPressed: () async {
            final ok = await ConfirmSheet.show(
              context: context,
              title: 'Cancel booking?',
              message: 'This will notify the fleet owner and driver.',
              confirmLabel: 'Cancel booking',
              destructive: true,
            );
            if (!ok || !context.mounted) return;
            await _cancelBooking(context);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: ColorConstants.persianRed,
          ),
          child: const Text('Cancel booking'),
        ),
      );
    }
    if (role == UserRole.fleetOwner) {
      if (booking.status == BookingStatus.pending) {
        buttons.add(
          ElevatedButton(
            onPressed: () => store.confirmBooking(booking.id),
            style: _primary,
            child: const Text('Confirm booking'),
          ),
        );
      }
      if (booking.status == BookingStatus.confirmed ||
          booking.status == BookingStatus.pending) {
        buttons.add(
          ElevatedButton(
            onPressed: () {
              RoutingHelper.pushToScreen(
                screen: AssignBookingView(bookingId: booking.id),
              );
            },
            style: _primary,
            child: const Text('Assign driver & vehicle'),
          ),
        );
      }
    }
    if (role == UserRole.driver) {
      if (booking.status == BookingStatus.accepted) {
        buttons.add(
          OutlinedButton(
            onPressed: () async {
              final ok = await ConfirmSheet.show(
                context: context,
                title: 'Cancel booking?',
                message: 'This will cancel the booking you accepted.',
                confirmLabel: 'Cancel booking',
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              await _cancelBooking(context, reason: 'Cancelled by driver');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: ColorConstants.persianRed,
            ),
            child: const Text('Cancel booking'),
          ),
        );
      }
      if (booking.status == BookingStatus.pending ||
          booking.status == BookingStatus.confirmed ||
          booking.status == BookingStatus.assigned) {
        buttons.add(
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => store.driverReject(booking.id),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _acceptBooking(context),
                  style: _primary,
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        );
      }
      if (booking.status == BookingStatus.accepted ||
          booking.status == BookingStatus.assigned ||
          booking.status == BookingStatus.pickup ||
          booking.status == BookingStatus.ongoing) {
        buttons.add(
          CustomButton(
            label: 'Open trip flow',
            btnColor: ColorConstants.dootxBrown,
            borderRadius: Dimensions.px12,
            onTap: () {
              RoutingHelper.pushToScreen(
                screen: DriverTripFlowView(bookingId: booking.id),
              );
            },
          ),
        );
        buttons.add(
          TextButton(
            onPressed: () {
              RoutingHelper.pushToScreen(
                screen: CustomerDetailsView(bookingId: booking.id),
              );
            },
            child: const Text('Customer details'),
          ),
        );
      }
    }
    if (buttons.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        color: ColorConstants.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              buttons[i],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _acceptBooking(BuildContext context) async {
    try {
      await store.driverAccept(booking.id);
    } catch (error) {
      if (!context.mounted) return;
      final message = error.toString().replaceFirst('Bad state: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _cancelBooking(
    BuildContext context, {
    String reason = 'Cancelled by user',
  }) async {
    try {
      await store.cancelBooking(booking.id, reason: reason);
    } catch (error) {
      if (!context.mounted) return;
      final message = error.toString().replaceFirst('Bad state: ', '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  ButtonStyle get _primary => ElevatedButton.styleFrom(
    backgroundColor: ColorConstants.dootxOrange,
    foregroundColor: ColorConstants.white,
    elevation: 0,
    minimumSize: const Size.fromHeight(48),
  );
}
