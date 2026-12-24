import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/fleet_booking_models.dart';
import '../auth/add_vehicle_view.dart';
import '../bookings/booking_list_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/store_scope.dart';
import 'vehicle_details_view.dart';

class FleetHubView extends StatelessWidget {
  final String userName;

  const FleetHubView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ColorConstants.alabaster,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: ColorConstants.white,
          foregroundColor: ColorConstants.dootxDarkText,
          title: const Text('Fleet'),
          bottom: const TabBar(
            labelColor: ColorConstants.dootxOrange,
            unselectedLabelColor: ColorConstants.dootxTextGray,
            tabs: [
              Tab(text: 'Vehicles'),
              Tab(text: 'Drivers'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _VehiclesTab(userName: userName),
            const _DriversTab(),
          ],
        ),
      ),
    );
  }
}

class _VehiclesTab extends StatelessWidget {
  final String userName;

  const _VehiclesTab({required this.userName});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final items = store.fleetVehicles;
        return Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  RoutingHelper.pushToScreen(
                    screen: AddVehicleView(
                      userName: userName,
                      returnToCaller: true,
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add vehicle'),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.local_shipping_outlined,
                      title: 'No fleet vehicles',
                      message: 'Register multiple vehicles to assign bookings.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final v = items[index];
                        final driver = store.driverById(v.assignedDriverId);
                        return ListTile(
                          onTap: () {
                            RoutingHelper.pushToScreen(
                              screen: VehicleDetailsView(vehicleId: v.id),
                            );
                          },
                          tileColor: ColorConstants.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(
                            v.plate,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${v.type} • ${driver?.name ?? 'Unassigned'}',
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(v.status),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DriversTab extends StatelessWidget {
  const _DriversTab();

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final items = store.drivers;
        return Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  RoutingHelper.pushToScreen(screen: const DriverFormView());
                },
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Add driver'),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.groups_outlined,
                      title: 'No drivers',
                      message: 'Add multiple drivers and assign them to vehicles.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final d = items[index];
                        final vehicle = store.vehicleById(d.assignedVehicleId);
                        return ListTile(
                          onTap: () {
                            RoutingHelper.pushToScreen(
                              screen: DriverDetailsManageView(driverId: d.id),
                            );
                          },
                          tileColor: ColorConstants.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          title: Text(d.name, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            vehicle?.plate ?? 'No vehicle assigned',
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class FleetBookingsView extends StatelessWidget {
  const FleetBookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    const tabs = <({String label, List<BookingStatus> statuses})>[
      (label: 'Pending', statuses: [BookingStatus.pending]),
      (
        label: 'Confirmed',
        statuses: [BookingStatus.confirmed, BookingStatus.assigned],
      ),
      (
        label: 'Ongoing',
        statuses: [BookingStatus.pickup, BookingStatus.ongoing],
      ),
      (label: 'Done', statuses: [BookingStatus.completed]),
      (
        label: 'Cancelled',
        statuses: [BookingStatus.cancelled, BookingStatus.rejected],
      ),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: ColorConstants.alabaster,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: ColorConstants.white,
          foregroundColor: ColorConstants.dootxDarkText,
          title: const Text('Bookings'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: ColorConstants.dootxOrange,
            unselectedLabelColor: ColorConstants.dootxTextGray,
            tabs: [for (final t in tabs) Tab(text: t.label)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final t in tabs)
              BookingListView(
                role: UserRole.fleetOwner,
                statuses: t.statuses,
                embedded: true,
              ),
          ],
        ),
      ),
    );
  }
}

class FleetDocumentsView extends StatelessWidget {
  const FleetDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: const Text('Documents'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Vehicle documents',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              ...store.fleetVehicles.map(
                (v) => ListTile(
                  tileColor: ColorConstants.white,
                  title: Text(v.plate),
                  subtitle: Text('${v.rcFrontDoc}, ${v.insuranceDoc}'),
                  onTap: () {
                    RoutingHelper.pushToScreen(
                      screen: VehicleDetailsView(vehicleId: v.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Driver documents',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              ...store.drivers.map(
                (d) => ListTile(
                  tileColor: ColorConstants.white,
                  title: Text(d.name),
                  subtitle: Text('${d.dlDoc}, ${d.aadhaarDoc}'),
                  onTap: () {
                    RoutingHelper.pushToScreen(
                      screen: DriverDetailsManageView(driverId: d.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FleetPerformanceView extends StatelessWidget {
  const FleetPerformanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final completed =
            store.bookingsForStatus(BookingStatus.completed).length;
        final ongoing = store.bookings
            .where((b) => b.status.isActive)
            .length;
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: const Text('Fleet performance'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _stat('Vehicles', '${store.vehicles.length}'),
              _stat('Drivers', '${store.drivers.length}'),
              _stat('In transit', '${store.inTransitCount}'),
              _stat('Active bookings', '$ongoing'),
              _stat('Completed trips', '$completed'),
              _stat(
                'Revenue',
                '₹${store.completedRevenue.toStringAsFixed(0)}',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String k, String v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: AppTextStyles.mediumText(
                fontSize: 14,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
          Text(
            v,
            style: AppTextStyles.boldText(
              fontSize: 20,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}
