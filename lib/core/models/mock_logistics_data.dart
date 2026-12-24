class TripSummary {
  final String id;
  final String pickup;
  final String drop;
  final String date;
  final String vehicle;
  final String status;
  final String price;
  final String distance;
  final String duration;

  const TripSummary({
    required this.id,
    required this.pickup,
    required this.drop,
    required this.date,
    required this.vehicle,
    required this.status,
    required this.price,
    this.distance = '250 km',
    this.duration = '4.5 hrs',
  });

  String get route => '$pickup → $drop';
}

class TruckListing {
  final String name;
  final String driver;
  final double rating;
  final String price;
  final String distance;
  final String eta;
  final String capacity;
  final String body;
  final String vehicleNumber;
  final int? vehicleId;

  const TruckListing({
    required this.name,
    required this.driver,
    required this.rating,
    required this.price,
    required this.distance,
    required this.eta,
    required this.capacity,
    required this.body,
    this.vehicleNumber = '',
    this.vehicleId,
  });
}

class DriverOffer {
  final String name;
  final String trips;
  final double rating;
  final String vehicle;
  final String eta;
  final String price;
  final String imageHint;

  const DriverOffer({
    required this.name,
    required this.trips,
    required this.rating,
    required this.vehicle,
    required this.eta,
    required this.price,
    this.imageHint = '',
  });
}

class NearbyLoad {
  final String id;
  final String pickup;
  final String drop;
  final String material;
  final String weight;
  final String price;
  final String distance;
  final String type;
  final String postedAgo;
  final String vehicleRequired;
  final String laborNote;
  final String advance;
  final bool fragile;
  final String consignor;

  const NearbyLoad({
    required this.pickup,
    required this.drop,
    required this.material,
    required this.weight,
    required this.price,
    required this.distance,
    this.id = 'LD-1001',
    this.type = 'FTL',
    this.postedAgo = '2h ago',
    this.vehicleRequired = 'Closed Container (14ft - 17ft)',
    this.laborNote = 'Loading/Unloading by driver not required',
    this.advance = '₹3,000 (20%)',
    this.fragile = false,
    this.consignor = 'TechLogistics India Pvt Ltd.',
  });
}

class FleetVehicleActivity {
  final String plate;
  final String driver;
  final String status;
  final String detail;
  final bool inTransit;

  const FleetVehicleActivity({
    required this.plate,
    required this.driver,
    required this.status,
    required this.detail,
    required this.inTransit,
  });
}

class WalletTxn {
  final String title;
  final String subtitle;
  final String amount;
  final bool isCredit;
  final String status;

  const WalletTxn({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    this.status = 'Completed',
  });
}

class MockLogisticsData {
  static const vehicles = [
    ('Mini Truck', 'Upto 1 Ton'),
    ('Pickup', 'Upto 1.5 Ton'),
    ('Tata Ace', '750 kg'),
    ('Canter', 'Upto 5 Ton'),
  ];

  static const recentTrips = [
    TripSummary(
      id: 'LD-8924',
      pickup: 'Delhi',
      drop: 'Jaipur',
      date: '12 Aug 2026',
      vehicle: 'Tata Ace',
      status: 'In Transit',
      price: '₹4,500',
    ),
    TripSummary(
      id: 'LD-8811',
      pickup: 'Mumbai',
      drop: 'Pune',
      date: '08 Aug 2026',
      vehicle: 'Pickup',
      status: 'Completed',
      price: '₹3,200',
    ),
  ];

  static const trucks = [
    TruckListing(
      name: 'Tata Ace (Open)',
      driver: 'Rajesh Kumar',
      rating: 4.8,
      price: '₹4,500',
      distance: '2.5 km away',
      eta: '15 mins',
      capacity: '1.5 Ton',
      body: 'Open',
    ),
    TruckListing(
      name: 'Mahindra Bolero Pickup',
      driver: 'Amit Singh',
      rating: 4.6,
      price: '₹4,800',
      distance: '4.1 km away',
      eta: '22 mins',
      capacity: '1.5 Ton',
      body: 'Open',
    ),
    TruckListing(
      name: 'Canter 14ft (Closed)',
      driver: 'Sunil Yadav',
      rating: 4.9,
      price: '₹7,200',
      distance: '6 km away',
      eta: '30 mins',
      capacity: '5 Ton',
      body: 'Closed',
    ),
  ];

  static const offers = [
    DriverOffer(
      name: 'Sunil Yadav',
      trips: '150+ Trips',
      rating: 4.9,
      vehicle: 'Pickup 1.5 Ton',
      eta: '20 mins',
      price: '₹4,800',
    ),
    DriverOffer(
      name: 'Amit Kumar',
      trips: '98+ Trips',
      rating: 4.7,
      vehicle: 'Tata Ace',
      eta: '35 mins',
      price: '₹4,500',
    ),
    DriverOffer(
      name: 'Rajesh Singh',
      trips: '210+ Trips',
      rating: 4.8,
      vehicle: 'Pickup 1.5 Ton',
      eta: '18 mins',
      price: '₹5,100',
    ),
  ];

  static const fleetActivity = [
    FleetVehicleActivity(
      plate: 'MH-12-AB-5678',
      driver: 'Rajesh S.',
      status: 'IN-TRANSIT',
      detail: 'En-route to Delhi (ETA: 4 hrs)',
      inTransit: true,
    ),
    FleetVehicleActivity(
      plate: 'KA-01-CD-1234',
      driver: 'Suresh K.',
      status: 'AVAILABLE',
      detail: 'Parked at Mumbai Hub',
      inTransit: false,
    ),
  ];

  static const walletTxns = [
    WalletTxn(
      title: 'Trip #TRP-8821',
      subtitle: 'Today, 10:45 AM',
      amount: '+₹ 24,500',
      isCredit: true,
    ),
    WalletTxn(
      title: 'Withdrawal to Bank',
      subtitle: 'Yesterday, 4:20 PM',
      amount: '-₹ 15,000',
      isCredit: false,
      status: 'Success',
    ),
    WalletTxn(
      title: 'Fuel Card Recharge',
      subtitle: 'Nov 12, 09:15 AM',
      amount: '-₹ 5,000',
      isCredit: false,
    ),
    WalletTxn(
      title: 'Toll Refund',
      subtitle: 'Nov 10, 11:30 AM',
      amount: '+₹ 450',
      isCredit: true,
    ),
  ];

  static List<NearbyLoad> loadsNear(String base) {
    final city = base.split(',').first.trim();
    final origin = city.isEmpty ? 'Delhi' : city;
    return [
      NearbyLoad(
        id: 'LD-2401',
        pickup: 'Okhla Phase 2, $origin',
        drop: 'Sitapura Ind. Area, Jaipur',
        material: 'Auto Parts',
        weight: '2.5 Tons',
        price: '₹15,000',
        distance: '270 km',
        type: 'FTL',
        postedAgo: '12m ago',
        fragile: false,
        advance: '₹3,000 (20%)',
      ),
      NearbyLoad(
        id: 'LD-2402',
        pickup: origin,
        drop: 'Agra',
        material: 'Electronics',
        weight: '2.5 Tons',
        price: '₹15,000',
        distance: '150 km',
        type: 'FTL',
        postedAgo: '1h ago',
        fragile: true,
        vehicleRequired: 'Closed Container (14ft - 17ft)',
        advance: '₹3,000 (20%)',
        consignor: 'TechLogistics India Pvt Ltd.',
      ),
      NearbyLoad(
        id: 'LD-2403',
        pickup: origin,
        drop: 'Lucknow',
        material: 'FMCG cartons',
        weight: '1.2 Ton',
        price: '₹6,200',
        distance: '420 km',
        type: 'PTL',
        postedAgo: '3h ago',
      ),
    ];
  }
}
