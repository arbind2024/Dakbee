import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../bookings/booking_details_view.dart';
import '../shared/notifications_view.dart';
import '../widgets/app/shell_chrome.dart';
import '../widgets/app/status_chip.dart';
import '../widgets/app/store_scope.dart';
import 'load_details_view.dart';

class DriverHomeView extends StatefulWidget {
  final String userName;
  final String baseLocation;
  final String vehicleLabel;

  const DriverHomeView({
    super.key,
    required this.userName,
    required this.baseLocation,
    this.vehicleLabel = 'DL-1M-AB-1234 • 14ft Eicher',
  });

  @override
  State<DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<DriverHomeView> {
  bool isOnline = false;

  @override
  Widget build(BuildContext context) {
    final loads = MockLogisticsData.loadsNear(widget.baseLocation);
    return ListView(
      padding: const EdgeInsets.only(bottom: Dimensions.px24),
      children: [
        ShellHeader(
          userName: widget.userName,
          subtitle: widget.vehicleLabel,
          onBellTap: () {
            RoutingHelper.pushToScreen(
              screen: const NotificationsView(
                audience: 'driver',
                role: UserRole.driver,
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isOnline ? StringConstants.online : StringConstants.offline,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px13,
                    color: isOnline
                        ? ColorConstants.dootxSuccess
                        : ColorConstants.dootxTextGray,
                  ),
                ),
              ),
              Switch.adaptive(
                value: isOnline,
                activeThumbColor: ColorConstants.dootxOrange,
                onChanged: (v) => setState(() => isOnline = v),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: _MetricCard(
                  label: StringConstants.todaysEarnings,
                  value: '₹3,200',
                  filled: false,
                ),
              ),
              const SizedBox(width: Dimensions.px10),
              Expanded(
                child: _MetricCard(
                  label: StringConstants.activeTrips,
                  value: '1',
                  filled: false,
                ),
              ),
              const SizedBox(width: Dimensions.px10),
              Expanded(
                child: _MetricCard(
                  label: StringConstants.availableLoads,
                  value: '${loads.length}',
                  filled: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.px20),
        BookingStoreBuilder(
          builder: (context, store) {
            final requests = store.driverInbox();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
                  child: Text(
                    'Booking requests',
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (requests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text('No active booking requests right now.'),
                  )
                else
                  ...requests.take(4).map(
                    (b) => Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: ListTile(
                        onTap: () {
                          RoutingHelper.pushToScreen(
                            screen: BookingDetailsView(
                              bookingId: b.id,
                              role: UserRole.driver,
                            ),
                          );
                        },
                        tileColor: ColorConstants.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        title: Text(
                          b.route,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${b.customerName} • ${b.price}',
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: BookingStatusChip(status: b.status),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: Dimensions.px12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  StringConstants.availableLoadsNearby,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px16,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.tune,
                  size: 16,
                  color: ColorConstants.dootxOrange,
                ),
                label: Text(
                  StringConstants.filter,
                  style: AppTextStyles.mediumText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxOrange,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...loads.map(
          (load) => Padding(
            padding: const EdgeInsets.fromLTRB(
              Dimensions.px20,
              0,
              Dimensions.px20,
              Dimensions.px12,
            ),
            child: _LoadCard(
              load: load,
              onOpen: () {
                RoutingHelper.pushToScreen(
                  screen: LoadDetailsView(load: load),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final bool filled;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: filled ? ColorConstants.dootxOrange : ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px14),
        border: filled ? null : Border.all(color: ColorConstants.dootxBorderGray),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px11,
              color: filled
                  ? ColorConstants.white.withValues(alpha: 0.9)
                  : ColorConstants.dootxTextGray,
            ),
          ),
          const SizedBox(height: Dimensions.px8),
          Text(
            value,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px22,
              color: filled ? ColorConstants.white : ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadCard extends StatelessWidget {
  final NearbyLoad load;
  final VoidCallback onOpen;

  const _LoadCard({required this.load, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.px8,
                    vertical: Dimensions.px4,
                  ),
                  decoration: BoxDecoration(
                    color: ColorConstants.dootxFieldBg,
                    borderRadius: BorderRadius.circular(Dimensions.px6),
                  ),
                  child: Text(
                    load.type,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px11,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
                const SizedBox(width: Dimensions.px8),
                Text(
                  load.postedAgo,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px12,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
                const Spacer(),
                Text(
                  load.price,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px18,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.px14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: ColorConstants.dootxOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 2,
                      height: 28,
                      color: ColorConstants.dootxBorderGray,
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: ColorConstants.dootxDarkText,
                          width: 2,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: Dimensions.px12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pickup',
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      Text(
                        load.pickup,
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px13,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px10),
                      Text(
                        'Drop',
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      Text(
                        load.drop,
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px13,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.px12),
            Text(
              '${load.distance} • ${load.weight} • ${load.material}',
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px12,
                color: ColorConstants.dootxTextGray,
              ),
            ),
            const SizedBox(height: Dimensions.px12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ColorConstants.dootxDarkText,
                      side: const BorderSide(color: ColorConstants.dootxBorderGray),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimensions.px10),
                      ),
                    ),
                    child: Text(StringConstants.callBroker),
                  ),
                ),
                const SizedBox(width: Dimensions.px10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onOpen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstants.dootxOrange,
                      foregroundColor: ColorConstants.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimensions.px10),
                      ),
                    ),
                    child: Text(StringConstants.sendQuote),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
