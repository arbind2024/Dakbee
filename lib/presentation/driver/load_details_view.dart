import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../../core/services/app_booking_store.dart';
import 'driver_trip_flow_view.dart';

class LoadDetailsView extends StatelessWidget {
  final NearbyLoad load;

  const LoadDetailsView({super.key, required this.load});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: RoutingHelper.pop,
          icon: const Icon(Icons.arrow_back, color: ColorConstants.dootxDarkText),
        ),
        title: Text(
          StringConstants.loadDetails,
          style: AppTextStyles.boldText(
            fontSize: Dimensions.px18,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Dimensions.px20),
        children: [
          Container(
            height: Dimensions.px140,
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
                  left: 24,
                  top: 28,
                  child: _MapPin(
                    label: load.pickup.split(',').first,
                    color: ColorConstants.dootxOrange,
                    icon: Icons.home_outlined,
                  ),
                ),
                Positioned(
                  right: 24,
                  bottom: 28,
                  child: _MapPin(
                    label: load.drop.split(',').first,
                    color: ColorConstants.dootxDarkText,
                    icon: Icons.location_on,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.px12,
              vertical: Dimensions.px14,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TripStat(icon: Icons.route, label: load.distance),
                _TripStat(icon: Icons.schedule, label: 'Est. 4h 30m'),
                _TripStat(icon: Icons.event, label: 'Oct 24, 08:00 AM'),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px12),
          Container(
            padding: const EdgeInsets.all(Dimensions.px14),
            decoration: BoxDecoration(
              color: ColorConstants.dootxVerifiedBlue,
              borderRadius: BorderRadius.circular(Dimensions.px12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: ColorConstants.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            StringConstants.verifiedConsignor,
                            style: AppTextStyles.mediumText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        load.consignor,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px12),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.inventory_2_outlined,
                  label: StringConstants.material,
                  value: load.material,
                  badge: load.fragile ? 'Fragile' : null,
                ),
              ),
              const SizedBox(width: Dimensions.px10),
              Expanded(
                child: _InfoTile(
                  icon: Icons.scale_outlined,
                  label: StringConstants.weight,
                  value: load.weight,
                  badge: 'LCV Required',
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.px16),
          Text(
            StringConstants.requirements,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px16,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          const SizedBox(height: Dimensions.px10),
          _RequirementRow(
            icon: Icons.local_shipping_outlined,
            text: load.vehicleRequired,
          ),
          _RequirementRow(
            icon: Icons.inventory_outlined,
            text: load.laborNote,
          ),
          const SizedBox(height: Dimensions.px80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: ColorConstants.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    load.price,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px24,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Advance ${load.advance}',
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Dimensions.px10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        AppHelper.showSnackBar(message: 'Quote sent');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ColorConstants.dootxDarkText,
                        side: const BorderSide(color: ColorConstants.dootxDarkText),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.px12),
                        ),
                      ),
                      child: Text(StringConstants.sendQuote),
                    ),
                  ),
                  const SizedBox(width: Dimensions.px10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final store = injector<AppBookingStore>();
                        final booking = await store.createBooking(
                          pickup: load.pickup,
                          drop: load.drop,
                          date: '',
                          vehicleType: load.vehicleRequired,
                          price: load.price,
                          customerName: load.consignor,
                          material: load.material,
                          weight: load.weight,
                          distance: load.distance,
                        );
                        await store.driverAccept(booking.id);
                        RoutingHelper.pushToScreen(
                          screen: DriverTripFlowView(bookingId: booking.id),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text('${StringConstants.acceptFor} ${load.price}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstants.dootxOrange,
                        foregroundColor: ColorConstants.white,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.px12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _MapPin({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: color,
          child: Icon(icon, size: 14, color: ColorConstants.white),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.boldText(
            fontSize: Dimensions.px11,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ],
    );
  }
}

class _TripStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TripStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: ColorConstants.dootxOrange),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.mediumText(
            fontSize: Dimensions.px11,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? badge;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ColorConstants.dootxOrange),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px11,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px15,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: ColorConstants.dootxFieldBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge!,
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px11,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequirementRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.px10),
      child: Row(
        children: [
          Icon(icon, color: ColorConstants.dootxOrange, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
