import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../../core/repository/app_repository.dart';
import '../../core/utils/data_state.dart';
import '../widgets/custom_widgets/custom_button.dart';
import 'booking_summary_view.dart';

class TruckSearchView extends StatefulWidget {
  final String pickup;
  final String drop;
  final String date;
  final String vehicleType;
  final String latitude;
  final String longitude;
  final String dropLatitude;
  final String dropLongitude;

  const TruckSearchView({
    super.key,
    required this.pickup,
    required this.drop,
    required this.latitude,
    required this.longitude,
    required this.dropLatitude,
    required this.dropLongitude,
    this.date = '',
    this.vehicleType = '',
  });

  @override
  State<TruckSearchView> createState() => _TruckSearchViewState();
}

class _TruckSearchViewState extends State<TruckSearchView> {
  String filter = 'All Types';
  bool _isLoading = true;
  String? _error;
  List<TruckListing> _trucks = [];

  @override
  void initState() {
    super.initState();
    _searchTrucks();
  }

  Future<void> _searchTrucks() async {
    final result = await injector<AppRepository>().searchVehicles(
      data: {
        'pickupLocation': widget.pickup,
        'dropLocation': widget.drop,
        'date': widget.date,
        'vehicleType': widget.vehicleType.toLowerCase(),
        'lat': double.tryParse(widget.latitude),
        'lng': double.tryParse(widget.longitude),
        'dropupLat': double.tryParse(widget.dropLatitude),
        'dropupLng': double.tryParse(widget.dropLongitude),
      },
    );
    if (!mounted) return;

    if (result is DataFailed<Map<String, dynamic>>) {
      setState(() {
        _error = result.error ?? 'Could not search for vehicles.';
        _isLoading = false;
      });
      return;
    }

    final response = result.data;
    if (response == null || _mapValue(response, 'status') == false) {
      setState(() {
        _error =
            _mapValue(
              response ?? const <String, dynamic>{},
              'message',
            )?.toString() ??
            'Could not search for vehicles.';
        _isLoading = false;
      });
      return;
    }

    final rows = _findVehicleRows(response);
    setState(() {
      _trucks = rows.map(_toTruckListing).toList();
      _isLoading = false;
    });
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
      'vehicles',
      'vehicleList',
      'availableVehicles',
      'drivers',
      'results',
      'items',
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

  TruckListing _toTruckListing(Map<String, dynamic> row) {
    dynamic valueFor(Map<String, dynamic> values, List<String> keys) {
      for (final entry in values.entries) {
        if (keys.any((key) => key.toLowerCase() == entry.key.toLowerCase())) {
          return entry.value;
        }
      }
      return null;
    }

    String text(List<String> keys, String fallback) {
      for (final key in keys) {
        final value = valueFor(row, [key]);
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      return fallback;
    }

    double number(List<String> keys, double fallback) {
      for (final key in keys) {
        final value = valueFor(row, [key]);
        if (value is num) return value.toDouble();
        if (value != null) {
          final parsed = double.tryParse(value.toString());
          if (parsed != null) return parsed;
        }
      }
      return fallback;
    }

    final vehicleData = valueFor(row, const ['vehicle']);
    final vehicle = vehicleData is Map
        ? Map<String, dynamic>.from(vehicleData)
        : const <String, dynamic>{};
    final vehicleIdValue =
        valueFor(row, const ['vehicleId', 'vehicleID', 'id']) ??
        valueFor(vehicle, const ['vehicleId', 'vehicleID', 'id']);
    final vehicleId = vehicleIdValue is num
        ? vehicleIdValue.toInt()
        : int.tryParse(vehicleIdValue?.toString() ?? '');
    final vehicleName =
        text(['vehicleName', 'truckName', 'vehicleType', 'name'], '') != ''
        ? text(['vehicleName', 'truckName', 'vehicleType', 'name'], '')
        : valueFor(vehicle, const ['vehicleType'])?.toString() ??
              valueFor(vehicle, const ['name'])?.toString() ??
              'Available vehicle';
    final body = text(['bodyType', 'body', 'vehicleType'], 'Open');
    final tripKm = number(const ['tripDistanceKm', 'TripDistanceKm'], -1);
    final nearbyKm = number(const ['distanceInKm', 'DistanceInKm'], -1);
    final distanceKm = tripKm > 0 ? tripKm : nearbyKm;
    final rate = number(const ['rate', 'Rate', 'price', 'fare', 'amount'], -1);
    return TruckListing(
      name: vehicleName,
      driver: text(['driverName', 'nameOfDriver'], 'Available driver'),
      rating: number(['rating', 'driverRating'], 0),
      price: rate >= 0 ? _formatRate(rate) : 'Contact for price',
      distance: distanceKm >= 0 ? _formatDistance(distanceKm) : 'Nearby',
      eta: text(['eta', 'estimatedArrival'], 'Available'),
      capacity: text([
        'capacity',
        'capacityTons',
        'loadCapacity',
      ], 'Capacity not provided'),
      body: body,
      vehicleNumber: text(['vehicleNumber', 'registrationNumber', 'plate'], ''),
      vehicleId: vehicleId,
    );
  }

  String _formatDistance(double km) {
    final text = km == km.roundToDouble()
        ? km.toInt().toString()
        : km.toStringAsFixed(2);
    return '$text km';
  }

  String _formatRate(double rate) {
    final text = rate == rate.roundToDouble()
        ? rate.toInt().toString()
        : rate.toStringAsFixed(2);
    return '₹$text';
  }

  dynamic _mapValue(Map<String, dynamic> map, String key) {
    for (final entry in map.entries) {
      if (entry.key.toLowerCase() == key.toLowerCase()) return entry.value;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final trucks = _trucks.where((t) {
      if (filter == 'Open') return t.body.toLowerCase() == 'open';
      if (filter == 'Closed') return t.body.toLowerCase() == 'closed';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        elevation: 0,
        foregroundColor: ColorConstants.dootxDarkText,
        title: Column(
          children: [
            Text(
              '${widget.pickup} → ${widget.drop}',
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px16,
                color: ColorConstants.dootxDarkText,
              ),
            ),
            Text(
              _trucks.isEmpty
                  ? 'Trip distance'
                  : '${_trucks.first.distance} • ${_trucks.first.eta}',
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px12,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.edit_outlined)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.px16,
          Dimensions.px8,
          Dimensions.px16,
          Dimensions.px24,
        ),
        children: [
          Container(
            height: Dimensions.px120,
            decoration: BoxDecoration(
              color: ColorConstants.dootxMapWash,
              borderRadius: BorderRadius.circular(Dimensions.px16),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.map_outlined,
                    size: 48,
                    color: ColorConstants.dootxMutedGray,
                  ),
                ),
                Positioned(
                  left: Dimensions.px16,
                  top: Dimensions.px16,
                  child: Text(
                    StringConstants.searchResults,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px16),
          Row(
            children: [
              Text(
                StringConstants.availableTrucks,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const Spacer(),
              const Icon(Icons.tune, size: 18),
              const SizedBox(width: 4),
              Text(
                StringConstants.filters,
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px13,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.px10),
          Wrap(
            spacing: Dimensions.px8,
            children: ['All Types', 'Open', 'Closed', 'Rating'].map((chip) {
              final selected = filter == chip;
              return ChoiceChip(
                label: Text(chip),
                selected: selected,
                selectedColor: ColorConstants.dootxChipSelected,
                onSelected: (_) => setState(() => filter = chip),
                side: BorderSide(
                  color: selected
                      ? ColorConstants.dootxOrange
                      : ColorConstants.dootxBorderGray,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: Dimensions.px12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Dimensions.px32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.px24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px14,
                  color: ColorConstants.milanoRed,
                ),
              ),
            )
          else if (trucks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.px24),
              child: Text(
                'No vehicles found for this route.',
                textAlign: TextAlign.center,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px14,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
            )
          else
            ...trucks.map(
              (truck) => Padding(
                padding: const EdgeInsets.only(bottom: Dimensions.px12),
                child: Container(
                  padding: const EdgeInsets.all(Dimensions.px14),
                  decoration: BoxDecoration(
                    color: ColorConstants.white,
                    borderRadius: BorderRadius.circular(Dimensions.px16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: Dimensions.px48,
                            height: Dimensions.px48,
                            decoration: BoxDecoration(
                              color: ColorConstants.dootxFieldBg,
                              borderRadius: BorderRadius.circular(
                                Dimensions.px10,
                              ),
                            ),
                            child: const Icon(Icons.local_shipping_outlined),
                          ),
                          const SizedBox(width: Dimensions.px12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  truck.name,
                                  style: AppTextStyles.boldText(
                                    fontSize: Dimensions.px14,
                                    color: ColorConstants.dootxDarkText,
                                  ),
                                ),
                                if (truck.vehicleNumber.isNotEmpty)
                                  Text(
                                    'Vehicle no. ${truck.vehicleNumber}',
                                    style: AppTextStyles.regularText(
                                      fontSize: Dimensions.px12,
                                      color: ColorConstants.dootxTextGray,
                                    ),
                                  ),
                                Text(
                                  '${truck.driver}  •  ★ ${truck.rating}',
                                  style: AppTextStyles.regularText(
                                    fontSize: Dimensions.px12,
                                    color: ColorConstants.dootxTextGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                truck.price,
                                style: AppTextStyles.boldText(
                                  fontSize: Dimensions.px16,
                                  color: ColorConstants.dootxDarkText,
                                ),
                              ),
                              Text(
                                'Fixed Price',
                                style: AppTextStyles.regularText(
                                  fontSize: Dimensions.px11,
                                  color: ColorConstants.dootxTextGray,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px12),
                      Row(
                        children: [
                          _Metric(Icons.location_on_outlined, truck.distance),
                          _Metric(Icons.schedule, truck.eta),
                          _Metric(Icons.shopping_bag_outlined, truck.capacity),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px12),
                      CustomButton(
                        label: StringConstants.bookNow,
                        btnColor: ColorConstants.dootxOrange,
                        borderRadius: Dimensions.px10,
                        height: Dimensions.px46,
                        onTap: () {
                          RoutingHelper.pushToScreen(
                            screen: BookingSummaryView(
                              pickup: widget.pickup,
                              drop: widget.drop,
                              date: widget.date,
                              truck: truck,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Metric(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: ColorConstants.dootxMutedGray),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px11,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
