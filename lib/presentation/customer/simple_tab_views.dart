import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../customer/live_tracking_view.dart';

class TripsTabView extends StatelessWidget {
  const TripsTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Dimensions.px20),
      children: [
        Text(
          StringConstants.trips,
          style: AppTextStyles.boldText(
            fontSize: Dimensions.px24,
            color: ColorConstants.dootxDarkText,
          ),
        ),
        const SizedBox(height: Dimensions.px12),
        ...MockLogisticsData.recentTrips.map(
          (trip) => Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.px10),
            child: ListTile(
              tileColor: ColorConstants.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.px12),
              ),
              title: Text(trip.route),
              subtitle: Text('${trip.status} • ${trip.date}'),
              trailing: Text(trip.price),
              onTap: () {
                RoutingHelper.pushToScreen(
                  screen: LiveTrackingView(
                    pickup: trip.pickup,
                    drop: trip.drop,
                    loadId: trip.id,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class BookingsTabView extends StatelessWidget {
  const BookingsTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const TripsTabView();
  }
}

class TrackTabView extends StatelessWidget {
  const TrackTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const LiveTrackingView(
      pickup: 'Delhi',
      drop: 'Jaipur',
      isDriverMode: true,
    );
  }
}
