class AppLocation {
  final String city;
  final String state;
  final String area;
  final String? formattedAddress;
  final double? latitude;
  final double? longitude;

  const AppLocation({
    required this.city,
    required this.state,
    this.area = '',
    this.formattedAddress,
    this.latitude,
    this.longitude,
  });

  String get displayName {
    if (formattedAddress != null && formattedAddress!.isNotEmpty) {
      return formattedAddress!;
    }
    if (area.isNotEmpty) return '$area, $city';
    return '$city, $state';
  }

  String get cityState => '$city, $state';
}

class AppLocations {
  /// Default base location on Add your vehicle, until GPS is chosen.
  static const AppLocation connaughtPlace = AppLocation(
    city: 'Delhi',
    state: 'Delhi',
    area: 'Connaught Place',
    latitude: 28.631451,
    longitude: 77.216721,
  );

  static const List<AppLocation> cities = [
    connaughtPlace,
    AppLocation(city: 'Delhi', state: 'Delhi', area: 'Okhla'),
    AppLocation(city: 'Mumbai', state: 'Maharashtra', area: 'Andheri East'),
    AppLocation(city: 'Mumbai', state: 'Maharashtra', area: 'Bhiwandi'),
    AppLocation(city: 'Pune', state: 'Maharashtra', area: 'Pimpri'),
    AppLocation(city: 'Jaipur', state: 'Rajasthan', area: 'Sitapura'),
    AppLocation(city: 'Bengaluru', state: 'Karnataka', area: 'Whitefield'),
    AppLocation(city: 'Hyderabad', state: 'Telangana', area: 'Patancheru'),
    AppLocation(city: 'Chennai', state: 'Tamil Nadu', area: 'Sriperumbudur'),
    AppLocation(city: 'Ahmedabad', state: 'Gujarat', area: 'Naroda'),
    AppLocation(city: 'Kolkata', state: 'West Bengal', area: 'Howrah'),
    AppLocation(city: 'Surat', state: 'Gujarat'),
    AppLocation(city: 'Nagpur', state: 'Maharashtra'),
    AppLocation(city: 'Indore', state: 'Madhya Pradesh'),
  ];

  static List<AppLocation> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return cities;
    return cities
        .where(
          (c) =>
              c.displayName.toLowerCase().contains(q) ||
              c.state.toLowerCase().contains(q),
        )
        .toList();
  }
}
