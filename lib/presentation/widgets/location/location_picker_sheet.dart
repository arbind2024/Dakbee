import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/models/app_location.dart';
import '../../../core/services/google_maps_geocoding_service.dart';

Future<AppLocation?> showLocationPickerSheet(
  BuildContext context, {
  required String title,
}) {
  return showModalBottomSheet<AppLocation>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ColorConstants.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(Dimensions.px20),
      ),
    ),
    builder: (_) => LocationPickerSheet(title: title),
  );
}

class LocationPickerSheet extends StatefulWidget {
  final String title;

  const LocationPickerSheet({super.key, required this.title});

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  final _searchController = TextEditingController();
  final _geocodingService = GoogleMapsGeocodingService();
  Timer? _debounce;
  List<AppLocation> _results = AppLocations.cities;
  bool _isSearching = false;
  bool _isLocating = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    _debounce?.cancel();
    if (query.length < 3) {
      setState(() {
        _results = AppLocations.search(query);
        _isSearching = false;
        _searchError = null;
      });
      return;
    }

    setState(() {
      _results = const [];
      _isSearching = true;
      _searchError = null;
    });
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _searchLocations(query);
    });
  }

  Future<void> _searchLocations(String query) async {
    try {
      final results = await _geocodingService.search(query);
      if (!mounted || query != _searchController.text.trim()) return;
      setState(() {
        _results = results;
        _isSearching = false;
      });
    } on DioException catch (error) {
      if (!mounted || query != _searchController.text.trim()) return;
      setState(() {
        _searchError = error.response?.data is Map
            ? (error.response!.data as Map)['error_message']?.toString()
            : error.message;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted || query != _searchController.text.trim()) return;
      setState(() {
        _searchError = error.toString();
        _isSearching = false;
      });
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) return;
    setState(() {
      _isLocating = true;
      _searchError = null;
    });

    try {
      await _ensureLocationAccess();
      final position = await _readCurrentPosition();
      final location = await _locationFromGps(position);
      if (!mounted) return;
      Navigator.pop(context, location);
    } catch (error) {
      if (!mounted) return;
      if (error is LocationServiceDisabledException) {
        await Geolocator.openLocationSettings();
      }
      setState(() {
        _isLocating = false;
        _searchError = _locationErrorMessage(error);
      });
    }
  }

  Future<void> _ensureLocationAccess() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      throw StateError('Turn on location services, then try again.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw StateError('Allow location access to use your current location.');
    }
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      throw StateError(
        'Location access is blocked. Enable it in Settings, then try again.',
      );
    }
  }

  Future<Position> _readCurrentPosition() async {
    final cached = await _recentPosition();
    if (cached != null) return cached;

    Object? lastError;
    final attempts = <LocationSettings>[
      _locationSettings(LocationAccuracy.medium, forceLocationManager: false),
      _locationSettings(LocationAccuracy.low, forceLocationManager: true),
    ];
    for (final settings in attempts) {
      try {
        return await Geolocator.getCurrentPosition(locationSettings: settings);
      } catch (error) {
        lastError = error;
        final fallback = await _recentPosition(maxAge: const Duration(hours: 6));
        if (fallback != null) return fallback;
      }
    }

    throw lastError ??
        StateError('Could not read your phone\'s GPS location.');
  }

  Future<Position?> _recentPosition({
    Duration maxAge = const Duration(minutes: 2),
  }) async {
    for (final forceManager in const [false, true]) {
      try {
        final position = await Geolocator.getLastKnownPosition(
          forceAndroidLocationManager: forceManager,
        );
        if (position == null) continue;
        final age = DateTime.now().difference(position.timestamp);
        if (!age.isNegative && age <= maxAge) return position;
      } catch (_) {}
    }
    return null;
  }

  LocationSettings _locationSettings(
    LocationAccuracy accuracy, {
    required bool forceLocationManager,
  }) {
    const timeout = Duration(seconds: 12);
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: accuracy,
        forceLocationManager: forceLocationManager,
        timeLimit: timeout,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return AppleSettings(
        accuracy: accuracy,
        activityType: ActivityType.other,
        timeLimit: timeout,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.medium,
      timeLimit: timeout,
    );
  }

  String _locationErrorMessage(Object error) {
    if (error is StateError && error.message.isNotEmpty) return error.message;
    if (error is PermissionDefinitionsNotFoundException) {
      return 'Location permission is not in this build. Stop the app and run it again.';
    }
    if (error is PermissionDeniedException) {
      return 'Allow location access to use your current location.';
    }
    if (error is LocationServiceDisabledException) {
      return 'Turn on your phone\'s location, then try again.';
    }
    if (error is TimeoutException) {
      return 'The phone did not return a location in time. Turn on GPS and try again.';
    }
    return 'Could not read your phone\'s GPS location.';
  }

  Future<AppLocation> _locationFromGps(Position position) async {
    try {
      final reversed = await _geocodingService.reverse(
        position.latitude,
        position.longitude,
      );
      if (reversed != null) return reversed;
    } catch (_) {}

    try {
      final places = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (places.isNotEmpty) {
        return _locationFromPlacemark(places.first, position);
      }
    } catch (_) {}

    return AppLocation(
      city: 'Current location',
      state: '',
      formattedAddress:
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}',
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  AppLocation _locationFromPlacemark(Placemark place, Position position) {
    final area = _firstText([
      place.subLocality,
      place.thoroughfare,
      place.name,
    ]);
    final city = _firstText([
      place.locality,
      place.subAdministrativeArea,
      area,
    ]);
    final state = place.administrativeArea?.trim() ?? '';
    final formatted = [
      place.subThoroughfare,
      place.thoroughfare,
      place.subLocality,
      place.locality,
      place.administrativeArea,
      place.postalCode,
    ].whereType<String>().map((part) => part.trim()).where((part) {
      return part.isNotEmpty;
    }).join(', ');

    return AppLocation(
      city: city.isEmpty ? 'Current location' : city,
      state: state,
      area: area,
      formattedAddress: formatted.isEmpty ? null : formatted,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  String _firstText(List<String?> values) {
    for (final value in values) {
      final text = value?.trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.78;
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.only(
          left: Dimensions.px20,
          right: Dimensions.px20,
          top: Dimensions.px12,
          bottom: MediaQuery.of(context).viewInsets.bottom + Dimensions.px16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: Dimensions.px40,
                height: Dimensions.px4,
                decoration: BoxDecoration(
                  color: ColorConstants.dootxBorderGray,
                  borderRadius: BorderRadius.circular(Dimensions.px8),
                ),
              ),
            ),
            const SizedBox(height: Dimensions.px16),
            Text(
              widget.title,
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px20,
                color: ColorConstants.dootxDarkText,
              ),
            ),
            const SizedBox(height: Dimensions.px6),
            Text(
              'Choose a city so we can match nearby trucks and loads.',
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.dootxTextGray,
              ),
            ),
            const SizedBox(height: Dimensions.px16),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search pickup or drop location',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: ColorConstants.dootxFieldBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.px12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: Dimensions.px12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: Dimensions.px40,
                height: Dimensions.px40,
                decoration: BoxDecoration(
                  color: ColorConstants.dootxChipSelected,
                  borderRadius: BorderRadius.circular(Dimensions.px10),
                ),
                child: _isLocating
                    ? const Padding(
                        padding: EdgeInsets.all(Dimensions.px10),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.my_location,
                        color: ColorConstants.dootxOrange,
                      ),
              ),
              title: Text(
                StringConstants.useCurrentLocation,
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px14,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              subtitle: Text(
                _isLocating
                    ? 'Reading your phone\'s GPS…'
                    : 'Uses your phone\'s GPS location',
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px12,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              onTap: _isLocating ? null : _useCurrentLocation,
            ),
            const Divider(),
            if (_isSearching)
              const Padding(
                padding: EdgeInsets.all(Dimensions.px20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_searchError != null)
              Padding(
                padding: const EdgeInsets.all(Dimensions.px12),
                child: Text(
                  _searchError!,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px12,
                    color: ColorConstants.milanoRed,
                  ),
                ),
              )
            else if (_searchController.text.trim().length >= 3 &&
                _results.isEmpty)
              const Padding(
                padding: EdgeInsets.all(Dimensions.px20),
                child: Center(child: Text('No matching locations found.')),
              ),
            Expanded(
              child: ListView.separated(
                itemCount: _results.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final loc = _results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: ColorConstants.dootxOrange,
                    ),
                    title: Text(
                      loc.displayName,
                      style: AppTextStyles.mediumText(
                        fontSize: Dimensions.px14,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                    subtitle: loc.state.isEmpty
                        ? null
                        : Text(
                            loc.state,
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.dootxTextGray,
                            ),
                          ),
                    onTap: () => Navigator.pop(context, loc),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
