import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../auth/add_vehicle_view.dart';
import '../bookings/booking_details_view.dart';
import '../customer/live_tracking_view.dart';
import '../shared/notifications_view.dart';
import '../widgets/app/shell_chrome.dart';
import '../widgets/app/store_scope.dart';
import 'fleet_hub_view.dart';
import 'vehicle_details_view.dart';

class FleetOwnerHomeView extends StatelessWidget {
  final String userName;

  const FleetOwnerHomeView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        return ListView(
          padding: const EdgeInsets.only(bottom: Dimensions.px24),
          children: [
            BrandHeader(
              avatarLetter: userName,
              onBellTap: () {
                RoutingHelper.pushToScreen(
                  screen: const NotificationsView(
                    audience: 'fleet',
                    role: UserRole.fleetOwner,
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Dimensions.px10,
                crossAxisSpacing: Dimensions.px10,
                childAspectRatio: 1.55,
                children: [
                  _StatCard(
                    label: StringConstants.totalVehicles,
                    value: '${store.fleetVehicles.length}',
                    icon: Icons.local_shipping_outlined,
                    onTap: () {
                      RoutingHelper.pushToScreen(
                        screen: FleetHubView(userName: userName),
                      );
                    },
                  ),
                  _StatCard(
                    label: StringConstants.inTransit,
                    value: '${store.inTransitCount}',
                    icon: Icons.alt_route,
                    highlight: true,
                    onTap: () {
                      RoutingHelper.pushToScreen(
                        screen: const FleetPerformanceView(),
                      );
                    },
                  ),
                  _StatCard(
                    label: StringConstants.available,
                    value: '${store.availableVehicleCount}',
                    icon: Icons.check_circle_outline,
                  ),
                  _StatCard(
                    label: StringConstants.maintenance,
                    value: '${store.maintenanceCount}',
                    icon: Icons.build_outlined,
                    danger: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.px16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
              child: ElevatedButton.icon(
                onPressed: () {
                  final active = store.bookings
                      .where((b) => b.status.isActive)
                      .toList();
                  final booking = active.isNotEmpty
                      ? active.first
                      : store.bookings.first;
                  RoutingHelper.pushToScreen(
                    screen: LiveTrackingView(
                      pickup: booking.pickup,
                      drop: booking.drop,
                      loadId: booking.id,
                      driverName: booking.driverName ?? 'Unassigned',
                      vehicle: booking.vehicleLabel ?? booking.vehicleType,
                    ),
                  );
                },
                icon: const Icon(Icons.my_location),
                label: Text(StringConstants.trackAllVehicles),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.dootxOrange,
                  foregroundColor: ColorConstants.white,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimensions.px12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Dimensions.px10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: AddVehicleView(
                            userName: userName,
                            returnToCaller: true,
                          ),
                        );
                      },
                      icon: const Icon(Icons.local_shipping_outlined, size: 18),
                      label: Text(StringConstants.addVehicle),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ColorConstants.dootxDarkText,
                        side: const BorderSide(
                          color: ColorConstants.dootxDarkText,
                        ),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.px10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimensions.px10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: const DriverFormView(),
                        );
                      },
                      icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                      label: Text(StringConstants.addDriver),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ColorConstants.dootxDarkText,
                        side: const BorderSide(
                          color: ColorConstants.dootxDarkText,
                        ),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.px10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: const FleetDocumentsView(),
                        );
                      },
                      child: const Text('Documents'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: const FleetPerformanceView(),
                        );
                      },
                      child: const Text('Performance'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.px8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
              child: Text(
                StringConstants.recentFleetActivity,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
            ),
            const SizedBox(height: Dimensions.px10),
            ...store.bookings.take(5).map(
              (item) => Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.px20,
                  0,
                  Dimensions.px20,
                  Dimensions.px12,
                ),
                child: ListTile(
                  onTap: () {
                    RoutingHelper.pushToScreen(
                      screen: BookingDetailsView(
                        bookingId: item.id,
                        role: UserRole.fleetOwner,
                      ),
                    );
                  },
                  tileColor: ColorConstants.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(item.route, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${item.status.label} • ${item.driverName ?? 'Unassigned'}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(item.price),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;
  final bool danger;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
    this.danger = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Dimensions.px14),
        decoration: BoxDecoration(
          color: highlight ? ColorConstants.dootxTealDark : ColorConstants.white,
          borderRadius: BorderRadius.circular(Dimensions.px14),
          border: highlight
              ? null
              : Border.all(color: ColorConstants.dootxBorderGray),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: highlight
                      ? ColorConstants.white
                      : ColorConstants.dootxTextGray,
                ),
                const Spacer(),
                Text(
                  value,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px24,
                    color: highlight
                        ? const Color(0xFF5EEAD4)
                        : danger
                            ? ColorConstants.persianRed
                            : ColorConstants.dootxDarkText,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.mediumText(
                fontSize: Dimensions.px11,
                color: highlight
                    ? ColorConstants.white.withValues(alpha: 0.85)
                    : ColorConstants.dootxTextGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
