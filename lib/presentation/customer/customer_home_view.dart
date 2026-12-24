import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/models/app_location.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/utils/data_state.dart';
import '../bookings/booking_details_view.dart';
import '../shared/notifications_view.dart';
import '../widgets/app/shell_chrome.dart';
import '../widgets/app/status_chip.dart';
import '../widgets/app/store_scope.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/location/location_input_field.dart';
import 'live_tracking_view.dart';
import 'truck_search_view.dart';

class CustomerHomeView extends StatefulWidget {
  final String userName;
  final VoidCallback onPostLoad;
  final VoidCallback? onOpenBookings;

  const CustomerHomeView({
    super.key,
    required this.userName,
    required this.onPostLoad,
    this.onOpenBookings,
  });

  @override
  State<CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<CustomerHomeView> {
  final pickupController = TextEditingController();
  final dropController = TextEditingController();
  AppLocation? _pickupLocation;
  AppLocation? _dropLocation;
  final dateController = TextEditingController();
  final _repository = injector<AppRepository>();
  List<({String label, String value, String detail})> vehicleOptions = [];
  String? vehicleOptionsError;
  bool isLoadingVehicleOptions = true;
  String vehicleType = '';

  @override
  void initState() {
    super.initState();
    _loadVehicleOptions();
  }

  @override
  void dispose() {
    pickupController.dispose();
    dropController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked == null) return;
    dateController.text =
        '${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year}';
    setState(() {});
  }

  Future<void> _loadVehicleOptions() async {
    final result = await _repository.getVehicleMasterData();
    if (!mounted) return;

    if (result is DataFailed<Map<String, dynamic>>) {
      setState(() {
        vehicleOptionsError = result.error ?? 'Could not load vehicle types.';
        isLoadingVehicleOptions = false;
      });
      return;
    }

    final response = result.data;
    if (response == null || _mapValue(response, 'status') == false) {
      setState(() {
        vehicleOptionsError =
            _mapValue(
              response ?? const <String, dynamic>{},
              'message',
            )?.toString() ??
            'Could not load vehicle types.';
        isLoadingVehicleOptions = false;
      });
      return;
    }

    final options = _parseVehicleOptions(response);
    setState(() {
      vehicleOptions = options;
      vehicleOptionsError = options.isEmpty
          ? 'No vehicle types are available.'
          : null;
      isLoadingVehicleOptions = false;
    });
  }

  List<({String label, String value, String detail})> _parseVehicleOptions(
    Map<String, dynamic> response,
  ) {
    final rows = _findVehicleRows(response);
    final options = <({String label, String value, String detail})>[];
    for (final row in rows) {
      final label = _firstText(row, const [
        'vehicleTypeName',
        'vehicleName',
        'vehicleType',
        'typeName',
        'name',
        'type',
        'category',
      ]);
      if (label == null) continue;
      final value =
          _firstText(row, const [
            'vehicleType',
            'type',
            'vehicleTypeName',
            'name',
            'category',
          ]) ??
          label;
      final detail =
          _firstText(row, const ['capacity', 'capacityTons', 'description']) ??
          '';
      options.add((label: label, value: value, detail: detail));
    }
    if (options.isEmpty) {
      for (final value in _findVehicleNames(response)) {
        options.add((label: value, value: value, detail: ''));
      }
    }
    return options;
  }

  List<String> _findVehicleNames(dynamic value) {
    if (value is List) {
      return value
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is! Map) return const [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      'data',
      'vehicleTypes',
      'vehicleTypeList',
      'vehicleMasterData',
      'vehicleTypeMaster',
      'vehicleMaster',
      'vehicleMasterList',
      'vehicles',
      'items',
      'results',
    ]) {
      final nested = _mapValue(map, key);
      if (nested is List) return _findVehicleNames(nested);
      if (nested is Map) {
        final names = _findVehicleNames(nested);
        if (names.isNotEmpty) return names;
      }
    }
    return const [];
  }

  List<Map<String, dynamic>> _findVehicleRows(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    }
    if (value is! Map) return const [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      'data',
      'vehicleTypes',
      'vehicleTypeList',
      'vehicleMasterData',
      'vehicleTypeMaster',
      'vehicleMaster',
      'vehicleMasterList',
      'vehicles',
      'items',
      'results',
    ]) {
      final nested = _mapValue(map, key);
      if (nested is List) return _findVehicleRows(nested);
      if (nested is Map) {
        final rows = _findVehicleRows(nested);
        if (rows.isNotEmpty) return rows;
      }
    }
    return const [];
  }

  String? _firstText(Map<String, dynamic> row, List<String> keys) {
    for (final entry in row.entries) {
      if (!keys.any((key) => key.toLowerCase() == entry.key.toLowerCase())) {
        continue;
      }
      final value = entry.value;
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  Future<({double latitude, double longitude})?> _coordinatesFor({
    required AppLocation? selected,
    required String address,
  }) async {
    final latitude = selected?.latitude;
    final longitude = selected?.longitude;
    if (latitude != null && longitude != null) {
      return (latitude: latitude, longitude: longitude);
    }
    final locations = await locationFromAddress(address);
    if (locations.isEmpty) return null;
    return (
      latitude: locations.first.latitude,
      longitude: locations.first.longitude,
    );
  }

  dynamic _mapValue(Map<String, dynamic> map, String key) {
    for (final entry in map.entries) {
      if (entry.key.toLowerCase() == key.toLowerCase()) return entry.value;
    }
    return null;
  }

  Future<void> _findTrucks() async {
    if (pickupController.text.trim().length < 2 ||
        dropController.text.trim().length < 2) {
      AppHelper.showSnackBar(
        message: StringConstants.pleaseSelectPickupAndDrop,
        isError: true,
      );
      return;
    }
    try {
      final pickup = await _coordinatesFor(
        selected: _pickupLocation,
        address: pickupController.text.trim(),
      );
      if (pickup == null) {
        AppHelper.showSnackBar(
          message: 'Could not find coordinates for the pickup location.',
          isError: true,
        );
        return;
      }
      final drop = await _coordinatesFor(
        selected: _dropLocation,
        address: dropController.text.trim(),
      );
      if (drop == null) {
        AppHelper.showSnackBar(
          message: 'Could not find coordinates for the drop location.',
          isError: true,
        );
        return;
      }

      final dateText = dateController.text.trim();
      final selectedDate = dateText.isEmpty
          ? DateTime.now().toUtc()
          : DateFormat('MM/dd/yyyy').parseStrict(dateText);
      final searchDate = dateText.isEmpty
          ? selectedDate.toIso8601String()
          : DateTime.utc(
              selectedDate.year,
              selectedDate.month,
              selectedDate.day,
            ).toIso8601String();
      RoutingHelper.pushToScreen(
        screen: TruckSearchView(
          pickup: pickupController.text.trim(),
          drop: dropController.text.trim(),
          date: searchDate,
          vehicleType: vehicleType,
          latitude: pickup.latitude.toString(),
          longitude: pickup.longitude.toString(),
          dropLatitude: drop.latitude.toString(),
          dropLongitude: drop.longitude.toString(),
        ),
      );
    } catch (error) {
      AppHelper.showSnackBar(
        message: 'Could not resolve pickup coordinates: $error',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        ShellHeader(
          userName: widget.userName,
          onBellTap: () {
            RoutingHelper.pushToScreen(
              screen: const NotificationsView(
                audience: 'customer',
                role: UserRole.customer,
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.px16),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringConstants.whereMoveGoods,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px18,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                const SizedBox(height: Dimensions.px16),
                LocationInputField(
                  hint: StringConstants.pickupLocationHint,
                  icon: Icons.radio_button_unchecked,
                  controller: pickupController,
                  pickerTitle: StringConstants.selectPickupLocation,
                  onLocationSelected: (location) {
                    _pickupLocation = location;
                  },
                ),
                const SizedBox(height: Dimensions.px10),
                LocationInputField(
                  hint: StringConstants.dropLocationHint,
                  icon: Icons.location_on_outlined,
                  iconColor: ColorConstants.dootxOrange,
                  controller: dropController,
                  pickerTitle: StringConstants.selectDropLocation,
                  onLocationSelected: (location) {
                    _dropLocation = location;
                  },
                ),
                const SizedBox(height: Dimensions.px10),
                GestureDetector(
                  onTap: _pickDate,
                  child: AbsorbPointer(
                    child: TextField(
                      controller: dateController,
                      decoration: InputDecoration(
                        hintText: StringConstants.dobHint,
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        filled: true,
                        fillColor: ColorConstants.dootxFieldBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Dimensions.px12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Dimensions.px10),
                PopupMenuButton<String>(
                  onSelected: (v) => setState(() => vehicleType = v),
                  itemBuilder: (_) => vehicleOptions
                      .map(
                        (option) => PopupMenuItem(
                          value: option.value,
                          child: Text(option.label),
                        ),
                      )
                      .toList(),
                  child: Container(
                    height: Dimensions.px52,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.px12,
                    ),
                    decoration: BoxDecoration(
                      color: ColorConstants.dootxFieldBg,
                      borderRadius: BorderRadius.circular(Dimensions.px12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          color: ColorConstants.dootxMutedGray,
                        ),
                        const SizedBox(width: Dimensions.px12),
                        Expanded(
                          child: Text(
                            isLoadingVehicleOptions
                                ? 'Loading vehicle types...'
                                : vehicleType.isEmpty
                                ? 'Select Vehicle Type'
                                : vehicleOptions
                                      .firstWhere(
                                        (option) => option.value == vehicleType,
                                        orElse: () => (
                                          label: vehicleType,
                                          value: vehicleType,
                                          detail: '',
                                        ),
                                      )
                                      .label,
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px14,
                              color: vehicleType.isEmpty
                                  ? ColorConstants.dootxMutedGray
                                  : ColorConstants.dootxDarkText,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: ColorConstants.dootxMutedGray,
                        ),
                      ],
                    ),
                  ),
                ),
                if (vehicleOptionsError != null) ...[
                  const SizedBox(height: Dimensions.px6),
                  Text(
                    vehicleOptionsError!,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.milanoRed,
                    ),
                  ),
                ],
                const SizedBox(height: Dimensions.px16),
                CustomButton(
                  label: StringConstants.findTrucks,
                  icon: Icons.search_rounded,
                  btnColor: ColorConstants.dootxBrown,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px52,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px16,
                    color: ColorConstants.white,
                  ),
                  onTap: _findTrucks,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Dimensions.px24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Text(
                StringConstants.popularVehicleTypes,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _findTrucks,
                child: Text(
                  StringConstants.viewAll,
                  style: AppTextStyles.mediumText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxBrown,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px12),
        SizedBox(
          height: Dimensions.px125,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
            scrollDirection: Axis.horizontal,
            itemCount: vehicleOptions.length,
            separatorBuilder: (_, _) => const SizedBox(width: Dimensions.px12),
            itemBuilder: (context, index) {
              final item = vehicleOptions[index];
              return GestureDetector(
                onTap: () => setState(() => vehicleType = item.value),
                child: Container(
                  width: Dimensions.px110,
                  padding: const EdgeInsets.all(Dimensions.px12),
                  decoration: BoxDecoration(
                    color: ColorConstants.white,
                    borderRadius: BorderRadius.circular(Dimensions.px14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        color: ColorConstants.dootxBrown,
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      Text(
                        item.detail,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: Dimensions.px24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _QuickAction(
                color: const Color(0xFFFFE0C2),
                icon: Icons.add,
                iconColor: ColorConstants.dootxOrange,
                label: StringConstants.bookTruck,
                onTap: _findTrucks,
              ),
              _QuickAction(
                color: ColorConstants.dootxFieldBg,
                icon: Icons.description_outlined,
                iconColor: ColorConstants.dootxTextGray,
                label: StringConstants.postLoad,
                onTap: widget.onPostLoad,
              ),
              _QuickAction(
                color: const Color(0xFFD9F3F1),
                icon: Icons.gps_fixed,
                iconColor: ColorConstants.dootxSuccess,
                label: StringConstants.trackTrip,
                onTap: () {
                  final store = injector<AppBookingStore>();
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
                      driverName: booking.driverName ?? 'Awaiting driver',
                      vehicle: booking.vehicleLabel ?? booking.vehicleType,
                    ),
                  );
                },
              ),
              _QuickAction(
                color: ColorConstants.dootxFieldBg,
                icon: Icons.directions_car_outlined,
                iconColor: ColorConstants.dootxTextGray,
                label: StringConstants.myVehicles,
                onTap: widget.onOpenBookings ?? () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Text(
                StringConstants.recentTrips,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onOpenBookings,
                child: Text(
                  StringConstants.seeAll,
                  style: AppTextStyles.mediumText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxBrown,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px10),
        BookingStoreBuilder(
          builder: (context, store) {
            final trips = store.bookings.take(4).toList();
            if (trips.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'No bookings yet. Search a vehicle to get started.',
                ),
              );
            }
            return Column(
              children: trips
                  .map(
                    (trip) => Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Dimensions.px20,
                        0,
                        Dimensions.px20,
                        Dimensions.px10,
                      ),
                      child: _StoreTripCard(bookingId: trip.id),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: Dimensions.px26,
            backgroundColor: color,
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: Dimensions.px8),
          Text(
            label,
            style: AppTextStyles.mediumText(
              fontSize: Dimensions.px11,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreTripCard extends StatelessWidget {
  final String bookingId;

  const _StoreTripCard({required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final trip = store.bookingById(bookingId);
        if (trip == null) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () {
            RoutingHelper.pushToScreen(
              screen: BookingDetailsView(
                bookingId: trip.id,
                role: UserRole.customer,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(Dimensions.px14),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip.route,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ),
                    BookingStatusChip(status: trip.status),
                  ],
                ),
                const SizedBox(height: Dimensions.px8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      trip.date,
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px12,
                        color: ColorConstants.dootxTextGray,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      trip.price,
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px16,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
