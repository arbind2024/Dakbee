import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/utils/data_state.dart';
import '../auth/add_vehicle_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/store_scope.dart';

class VehicleDetailsView extends StatefulWidget {
  final String vehicleId;
  final bool loadFromApi;

  const VehicleDetailsView({
    super.key,
    required this.vehicleId,
    this.loadFromApi = false,
  });

  @override
  State<VehicleDetailsView> createState() => _VehicleDetailsViewState();
}

class _VehicleDetailsViewState extends State<VehicleDetailsView> {
  FleetVehicle? _apiVehicle;
  bool _loading = false;
  String? _loadError;
  Map<String, dynamic>? _apiData;
  Map<String, dynamic>? _rate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.loadFromApi) {
        _loadVehicle();
      } else {
        _loadRate();
      }
    });
  }

  Future<void> _loadVehicle() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final result = await injector<AppRepository>().getVehicleById(
        vehicleId: widget.vehicleId,
      );
      if (result is DataFailed<Map<String, dynamic>>) {
        throw StateError(result.error ?? 'Could not load vehicle details.');
      }
      final response = result.data;
      if (response == null || response['status'] != true) {
        throw StateError(
          response?['message']?.toString() ?? 'Could not load vehicle details.',
        );
      }
      final data = response['data'];
      if (data is! Map) {
        throw StateError('Invalid vehicle details response.');
      }

      final item = Map<String, dynamic>.from(data);
      final plate = item['vehicleNumber']?.toString() ?? '';
      final capacity = double.tryParse(item['capacityTons']?.toString() ?? '');
      final capacityText = capacity == null
          ? 'Not available'
          : (capacity == capacity.roundToDouble()
                ? '${capacity.toInt()} tons'
                : '${capacity.toStringAsFixed(2)} tons');

      if (!mounted) return;
      setState(() {
        _apiData = item;
        _rate = null;
        _apiVehicle = FleetVehicle(
          id: item['id']?.toString() ?? widget.vehicleId,
          plate: plate,
          type: item['category']?.toString() ?? 'Vehicle',
          body: item['bodyType']?.toString() ?? 'Not available',
          capacity: capacityText,
          baseLocation:
              item['baseLocation']?.toString() ??
              item['operatingPincode']?.toString() ??
              'Not available',
          rcNumber: item['rcNumber']?.toString() ?? '',
          status: item['isActive'] == true ? 'AVAILABLE' : 'INACTIVE',
          rcFrontDoc: item['rcFront']?.toString() ?? 'RC Front',
          rcBackDoc: item['rcBack']?.toString() ?? 'RC Back',
          insuranceDoc: item['insuranceExpiry']?.toString() ?? 'Insurance',
          ownedByDriver: true,
        );
      });
      await _loadRate(ownerId: item['userId']?.toString());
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

  Future<void> _loadRate({String? ownerId}) async {
    final vehicleId = int.tryParse(widget.vehicleId);
    if (vehicleId == null) return;
    final resolvedOwnerId = ownerId?.trim().isNotEmpty == true
        ? ownerId!.trim()
        : (await SharedPrefHelper.getString(SharedPrefs.userId))?.trim();
    if (resolvedOwnerId == null || resolvedOwnerId.isEmpty) return;

    final result = await injector<AppRepository>().getVehicleRatesByOwnerId(
      ownerId: resolvedOwnerId,
    );
    if (!mounted || result is DataFailed<Map<String, dynamic>>) return;
    final data = result.data?['data'];
    if (data is! List) return;
    Map<String, dynamic>? match;
    for (final item in data.whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      final id = int.tryParse('${row['VehicleId'] ?? row['vehicleId'] ?? ''}');
      if (id == vehicleId) match = row;
    }
    if (!mounted) return;
    setState(() => _rate = match);
  }

  String _rateValue(List<String> keys) {
    final rate = _rate;
    if (rate == null) return 'Not set';
    for (final key in keys) {
      for (final entry in rate.entries) {
        if (entry.key.toLowerCase() != key.toLowerCase()) continue;
        final text = entry.value?.toString().trim() ?? '';
        if (text.isEmpty || text.toLowerCase() == 'null') continue;
        final parsed = double.tryParse(text);
        if (parsed == null) return text;
        return parsed == parsed.roundToDouble()
            ? parsed.toInt().toString()
            : parsed.toString();
      }
    }
    return 'Not set';
  }

  List<Widget> _rateRows() {
    return [
      const SizedBox(height: 16),
      Text(
        'Vehicle rate',
        style: AppTextStyles.boldText(
          fontSize: 16,
          color: ColorConstants.dootxDarkText,
        ),
      ),
      const SizedBox(height: 8),
      _row('Category', _rateValue(const ['vehicleCategory'])),
      _row('Container length', _rateValue(const ['containerLength'])),
      _row('Max weight (ton)', _rateValue(const ['maxWeightTon'])),
      _row('Base km', _rateValue(const ['baseKm'])),
      _row('Base fare', _rateValue(const ['baseFare'])),
      _row('Per km rate', _rateValue(const ['perKmRate'])),
      _row('PTL load', _rateValue(const ['ptlLoad'])),
      _row('PTL rate', _rateValue(const ['ptlRate'])),
      _row('Owner margin', _rateValue(const ['ownerMargin'])),
    ];
  }

  Future<void> _editVehicle(FleetVehicle vehicle) async {
    await RoutingHelper.pushToScreen(
      screen: AddVehicleView(
        userName: 'User',
        returnToCaller: true,
        editing: vehicle,
      ),
    );
    if (!mounted) return;
    if (widget.loadFromApi) {
      await _loadVehicle();
    } else {
      await _loadRate();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loadFromApi) {
      if (_loading && _apiVehicle == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (_loadError != null && _apiVehicle == null) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: const Text('Vehicle details'),
          ),
          body: EmptyStateView(
            icon: Icons.error_outline,
            title: 'Could not load vehicle',
            message: _loadError!,
          ),
        );
      }
      return _buildApiDetails(context);
    }

    return BookingStoreBuilder(
      builder: (context, store) {
        final vehicle = store.vehicleById(widget.vehicleId);
        if (vehicle == null) {
          return const Scaffold(
            body: EmptyStateView(
              icon: Icons.local_shipping_outlined,
              title: 'Vehicle not found',
              message: 'It may have been removed from the fleet.',
            ),
          );
        }
        final driver = store.driverById(vehicle.assignedDriverId);
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: Text(vehicle.plate),
            actions: [
              IconButton(
                onPressed: () => _editVehicle(vehicle),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () async {
                  final ok = await ConfirmSheet.show(
                    context: context,
                    title: 'Delete vehicle?',
                    message: '${vehicle.plate} will be removed from the fleet.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                  if (ok) {
                    store.deleteVehicle(vehicle.id);
                    RoutingHelper.pop();
                  }
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _row('Type', vehicle.type),
              _row('Body', vehicle.body),
              _row('Capacity', vehicle.capacity),
              _row('Base', vehicle.baseLocation),
              _row(
                'RC',
                vehicle.rcNumber.isEmpty ? 'Pending' : vehicle.rcNumber,
              ),
              _row('Status', vehicle.status),
              _row('Assigned driver', driver?.name ?? 'Unassigned'),
              ..._rateRows(),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showModalBottomSheet<String>(
                    context: context,
                    builder: (ctx) {
                      return ListView(
                        children: [
                          const ListTile(title: Text('Assign a driver')),
                          ...store.drivers.map(
                            (d) => ListTile(
                              title: Text(d.name),
                              onTap: () => Navigator.pop(ctx, d.id),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                  if (picked != null) {
                    store.assignDriverToVehicle(
                      driverId: picked,
                      vehicleId: vehicle.id,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.dootxOrange,
                  foregroundColor: ColorConstants.white,
                ),
                child: const Text('Assign driver to this vehicle'),
              ),
              const SizedBox(height: 16),
              Text(
                'Documents',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              _doc(vehicle.rcFrontDoc),
              _doc(vehicle.rcBackDoc),
              _doc(vehicle.insuranceDoc),
            ],
          ),
        );
      },
    );
  }

  Widget _buildApiDetails(BuildContext context) {
    final vehicle = _apiVehicle!;
    final data = _apiData!;
    final pincode = data['operatingPincode']?.toString() ?? '';
    final completeAddress = data['completeAddress']?.toString() ?? '';

    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        foregroundColor: ColorConstants.dootxDarkText,
        title: Text(vehicle.plate),
        actions: [
          IconButton(
            onPressed: () => _editVehicle(vehicle),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
          ),
          IconButton(
            onPressed: _loadVehicle,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _row('Type', vehicle.type),
          _row('Body', vehicle.body),
          _row('Capacity', vehicle.capacity),
          _row('Base', vehicle.baseLocation),
          if (pincode.isNotEmpty) _row('PIN code', pincode),
          if (completeAddress.isNotEmpty) _row('Address', completeAddress),
          _row('RC', vehicle.rcNumber.isEmpty ? 'Pending' : vehicle.rcNumber),
          _row('Status', vehicle.status),
          _row('Insurance expiry', _formatDate(data['insuranceExpiry'])),
          _row('Permit expiry', _formatDate(data['permitExpiry'])),
          _row('Fitness expiry', _formatDate(data['fitnessExpiry'])),
          ..._rateRows(),
          const SizedBox(height: 16),
          Text(
            'Documents',
            style: AppTextStyles.boldText(
              fontSize: 16,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          const SizedBox(height: 8),
          _doc(vehicle.rcFrontDoc),
          _doc(vehicle.rcBackDoc),
        ],
      ),
    );
  }

  String _formatDate(dynamic value) {
    final text = value?.toString();
    if (text == null || text.isEmpty) return 'Pending';
    final date = DateTime.tryParse(text);
    if (date == null) return text;
    return '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}-${date.year}';
  }

  Widget _row(String k, String v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Text(k)),
          Flexible(
            child: Text(
              v,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.mediumText(
                fontSize: 13,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doc(String name) {
    return ListTile(
      tileColor: ColorConstants.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: const Icon(Icons.description_outlined),
      title: Text(name),
      trailing: const Text('Uploaded'),
      onTap: () => AppHelper.showSnackBar(message: '$name preview (demo)'),
    );
  }
}

class DriverFormView extends StatefulWidget {
  final FleetDriver? editing;

  const DriverFormView({super.key, this.editing});

  @override
  State<DriverFormView> createState() => _DriverFormViewState();
}

class _DriverFormViewState extends State<DriverFormView> {
  late final name = TextEditingController(text: widget.editing?.name ?? '');
  late final phone = TextEditingController(text: widget.editing?.phone ?? '');
  late final license = TextEditingController(
    text: widget.editing?.license ?? '',
  );
  late final aadhaar = TextEditingController(
    text: widget.editing?.aadhaar ?? '',
  );
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    license.dispose();
    aadhaar.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (name.text.trim().length < 3 || license.text.trim().length < 4) {
      AppHelper.showSnackBar(
        message: 'Enter driver name and license number',
        isError: true,
      );
      return;
    }
    setState(() => saving = true);
    await Future.delayed(const Duration(milliseconds: 300));
    final store = injector<AppBookingStore>();
    if (widget.editing == null) {
      store.addDriver(
        name: name.text.trim(),
        phone: phone.text.trim().isEmpty
            ? '+91 90000 00000'
            : phone.text.trim(),
        license: license.text.trim(),
        aadhaar: aadhaar.text.trim(),
      );
    } else {
      store.updateDriver(
        widget.editing!.copyWith(
          name: name.text.trim(),
          phone: phone.text.trim(),
          license: license.text.trim(),
          aadhaar: aadhaar.text.trim(),
        ),
      );
    }
    if (mounted) {
      setState(() => saving = false);
      RoutingHelper.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        foregroundColor: ColorConstants.dootxDarkText,
        title: Text(widget.editing == null ? 'Add driver' : 'Edit driver'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone'),
          ),
          TextField(
            controller: license,
            decoration: const InputDecoration(labelText: 'Driving license'),
          ),
          TextField(
            controller: aadhaar,
            decoration: const InputDecoration(labelText: 'Aadhaar (optional)'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.dootxOrange,
              foregroundColor: ColorConstants.white,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(saving ? 'Saving...' : 'Save driver'),
          ),
        ),
      ),
    );
  }
}

class DriverDetailsManageView extends StatelessWidget {
  final String driverId;

  const DriverDetailsManageView({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final driver = store.driverById(driverId);
        if (driver == null) {
          return const Scaffold(
            body: EmptyStateView(
              icon: Icons.person_off_outlined,
              title: 'Driver not found',
              message: 'This driver was removed from the fleet.',
            ),
          );
        }
        final vehicle = store.vehicleById(driver.assignedVehicleId);
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: AppBar(
            backgroundColor: ColorConstants.white,
            foregroundColor: ColorConstants.dootxDarkText,
            title: Text(driver.name),
            actions: [
              IconButton(
                onPressed: () {
                  RoutingHelper.pushToScreen(
                    screen: DriverFormView(editing: driver),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () async {
                  final ok = await ConfirmSheet.show(
                    context: context,
                    title: 'Delete driver?',
                    message: '${driver.name} will be removed.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                  if (ok) {
                    store.deleteDriver(driver.id);
                    RoutingHelper.pop();
                  }
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ListTile(
                tileColor: ColorConstants.white,
                title: Text(driver.phone),
                subtitle: Text('License ${driver.license}'),
              ),
              const SizedBox(height: 8),
              ListTile(
                tileColor: ColorConstants.white,
                title: Text(vehicle?.displayName ?? 'No vehicle assigned'),
                subtitle: Text('Rating ${driver.rating} • ${driver.status}'),
              ),
              const SizedBox(height: 12),
              Text(
                'Documents',
                style: AppTextStyles.boldText(
                  fontSize: 16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              ListTile(
                tileColor: ColorConstants.white,
                leading: const Icon(Icons.badge_outlined),
                title: Text(driver.dlDoc),
                trailing: const Text('Uploaded'),
              ),
              ListTile(
                tileColor: ColorConstants.white,
                leading: const Icon(Icons.badge_outlined),
                title: Text(driver.aadhaarDoc),
                trailing: const Text('Uploaded'),
              ),
            ],
          ),
        );
      },
    );
  }
}
