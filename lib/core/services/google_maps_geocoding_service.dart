import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import '../models/app_location.dart';

class GoogleMapsGeocodingService {
  GoogleMapsGeocodingService({Dio? dio}) : _dio = dio ?? Dio();

  static const String _buildApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const MethodChannel _channel = MethodChannel(
    'com.app.daakbee/google_maps',
  );
  static const String _geocodingUrl =
      'https://maps.googleapis.com/maps/api/geocode/json';

  final Dio _dio;
  Future<String>? _apiKeyFuture;

  Future<List<AppLocation>> search(String address) {
    return _lookup({'address': address});
  }

  Future<AppLocation?> reverse(double latitude, double longitude) async {
    final results = await _lookup({
      'latlng': '$latitude,$longitude',
    });
    return results.isEmpty ? null : results.first;
  }

  Future<List<AppLocation>> _lookup(Map<String, dynamic> query) async {
    final apiKey = await (_apiKeyFuture ??= _loadApiKey());

    final response = await _dio.get<Map<String, dynamic>>(
      _geocodingUrl,
      queryParameters: {...query, 'key': apiKey},
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Google returned an empty response.');
    }

    final status = data['status']?.toString();
    if (status == 'ZERO_RESULTS') return const [];
    if (status != 'OK') {
      final details = data['error_message']?.toString();
      throw StateError(
        details?.isNotEmpty == true
            ? 'Google location search failed: $details'
            : 'Google location search failed: ${status ?? 'unknown status'}.',
      );
    }

    final results = data['results'];
    if (results is! List) {
      throw const FormatException(
        'Google returned location data in an unexpected format.',
      );
    }
    return results.whereType<Map>().map(_toAppLocation).toList();
  }

  Future<AppLocation?> geocode(String address) async {
    final results = await search(address);
    return results.isEmpty ? null : results.first;
  }

  Future<String> _loadApiKey() async {
    if (_buildApiKey.isNotEmpty) return _buildApiKey;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final apiKey = await _channel.invokeMethod<String>('getApiKey');
      if (apiKey != null && apiKey.trim().isNotEmpty) return apiKey.trim();
    }
    throw StateError(
      'Google Maps API key is unavailable. Configure it in the Android '
      'manifest or provide GOOGLE_MAPS_API_KEY at build time.',
    );
  }

  AppLocation _toAppLocation(Map<dynamic, dynamic> result) {
    final formattedAddress = result['formatted_address']?.toString() ?? '';
    final components = result['address_components'];
    String? city;
    String? state;
    String? area;
    if (components is List) {
      for (final item in components.whereType<Map>()) {
        final types = item['types'];
        if (types is! List) continue;
        final names = types.map((type) => type.toString()).toSet();
        final name = item['long_name']?.toString() ?? '';
        if (names.contains('locality') ||
            (city == null && names.contains('administrative_area_level_2'))) {
          city ??= name;
        }
        if (names.contains('administrative_area_level_1')) state = name;
        if (names.contains('sublocality') ||
            names.contains('neighborhood') ||
            names.contains('sublocality_level_1')) {
          area ??= name;
        }
      }
    }

    final geometry = result['geometry'];
    final coordinates = geometry is Map ? geometry['location'] : null;
    final latitude = coordinates is Map
        ? (coordinates['lat'] as num?)?.toDouble()
        : null;
    final longitude = coordinates is Map
        ? (coordinates['lng'] as num?)?.toDouble()
        : null;
    if (latitude == null || longitude == null) {
      throw const FormatException(
        'Google location result did not include coordinates.',
      );
    }

    return AppLocation(
      city: city ?? formattedAddress,
      state: state ?? '',
      area: area ?? '',
      formattedAddress: formattedAddress,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
