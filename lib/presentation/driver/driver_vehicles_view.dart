import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/utils/data_state.dart';
import '../auth/add_vehicle_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/store_scope.dart';
import '../fleet_owner/vehicle_details_view.dart';

class DriverVehiclesView extends StatefulWidget {
  final String userName;
  final bool fleetMode;

  const DriverVehiclesView({
    super.key,
    required this.userName,
    this.fleetMode = false,
  });

  @override
  State<DriverVehiclesView> createState() => _DriverVehiclesViewState();
}

class _DriverVehiclesViewState extends State<DriverVehiclesView> {
  bool _loading = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    if (!widget.fleetMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadVehicles());
    }
  }

  Future<void> _loadVehicles() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final userId = (await SharedPrefHelper.getString(
        SharedPrefs.userId,
      ))?.trim();
      if (userId == null || userId.isEmpty) {
        throw StateError('Could not determine the logged-in user.');
      }

      final result = await injector<AppRepository>().getVehiclesByUserId(
        userId: userId,
      );
      if (result is DataFailed<Map<String, dynamic>>) {
        throw StateError(result.error ?? 'Could not load vehicles.');
      }

      final response = result.data;
      if (response == null || response['status'] != true) {
        throw StateError(
          response?['message']?.toString() ?? 'Could not load vehicles.',
        );
      }

      final data = response['data'];
      if (data is! List) {
        throw StateError('Invalid vehicle response.');
      }

      final vehicles = data
          .whereType<Map>()
          .map((item) => _vehicleFromJson(Map<String, dynamic>.from(item)))
          .toList();
      if (!mounted) return;
      injector<AppBookingStore>().replaceDriverVehicles(vehicles);
    } catch (error) {
      if (mounted) {
        setState(
          () => _loadError = error
              .toString()
              .replaceFirst('Bad state: ', '')
              .replaceFirst('StateError: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  FleetVehicle _vehicleFromJson(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    final plate = item['vehicleNumber']?.toString() ?? '';
    final category = item['category']?.toString() ?? 'Vehicle';
    final body = item['bodyType']?.toString() ?? '';
    final capacity = item['capacityTons'];
    final baseLocation =
        item['baseLocation']?.toString() ??
        item['operatingPincode']?.toString() ??
        '';
    final rcNumber = item['rcNumber']?.toString() ?? '';
    final isActive = item['isActive'] == true;

    return FleetVehicle(
      id: id.isEmpty ? 'API-$plate' : id,
      plate: plate,
      type: category,
      body: body,
      capacity: '${_formatCapacity(capacity)} tons',
      baseLocation: baseLocation,
      rcNumber: rcNumber,
      status: isActive ? 'AVAILABLE' : 'INACTIVE',
      rcFrontDoc: item['rcFront']?.toString() ?? 'RC Front',
      rcBackDoc: item['rcBack']?.toString() ?? 'RC Back',
      ownedByDriver: true,
    );
  }

  String _formatCapacity(dynamic value) {
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null) return '0';
    return parsed == parsed.roundToDouble()
        ? parsed.toInt().toString()
        : parsed.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final items = widget.fleetMode
            ? store.fleetVehicles
            : store.driverOwnedVehicles;
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.fleetMode ? 'Fleet vehicles' : 'My vehicles',
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px22,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: AddVehicleView(
                            userName: widget.userName,
                            returnToCaller: true,
                            ownedByDriver: !widget.fleetMode,
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading && items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.local_shipping_outlined,
                        title: _loadError ?? 'No vehicles registered',
                        message: _loadError == null
                            ? 'Register multiple vehicles to assign them to trips.'
                            : 'Pull down to try loading your vehicles again.',
                        actionLabel: 'Register vehicle',
                        onAction: () {
                          RoutingHelper.pushToScreen(
                            screen: AddVehicleView(
                              userName: widget.userName,
                              returnToCaller: true,
                              ownedByDriver: !widget.fleetMode,
                            ),
                          );
                        },
                      )
                    : RefreshIndicator(
                        onRefresh: _loadVehicles,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final v = items[index];
                            return _VehicleTile(
                              vehicle: v,
                              onTap: () {
                                RoutingHelper.pushToScreen(
                                  screen: VehicleDetailsView(
                                    vehicleId: v.id,
                                    loadFromApi: true,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VehicleTile extends StatelessWidget {
  final FleetVehicle vehicle;
  final VoidCallback onTap;

  const _VehicleTile({required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: ColorConstants.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: const CircleAvatar(
        backgroundColor: ColorConstants.dootxFieldBg,
        child: Icon(Icons.local_shipping_outlined),
      ),
      title: Text(
        vehicle.plate,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.boldText(
          fontSize: 15,
          color: ColorConstants.dootxDarkText,
        ),
      ),
      subtitle: Text(
        '${vehicle.type} • ${vehicle.capacity} • ${vehicle.status}',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
