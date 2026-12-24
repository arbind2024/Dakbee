import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../widgets/custom_widgets/custom_button.dart';

class LiveTrackingView extends StatelessWidget {
  final String pickup;
  final String drop;
  final String loadId;
  final String driverName;
  final String vehicle;
  final bool isDriverMode;

  const LiveTrackingView({
    super.key,
    required this.pickup,
    required this.drop,
    this.loadId = 'LD-8924',
    this.driverName = 'Sunil Kumar',
    this.vehicle = 'DL 01 TR 1234 • Ashok Leyland',
    this.isDriverMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.dootxMapWash,
      appBar: AppBar(
        backgroundColor: ColorConstants.white,
        elevation: 0,
        foregroundColor: ColorConstants.dootxDarkText,
        title: Text(
          'Load #$loadId',
          style: AppTextStyles.boldText(
            fontSize: Dimensions.px16,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Dimensions.px16),
            child: Container(
              padding: const EdgeInsets.all(Dimensions.px14),
              decoration: BoxDecoration(
                color: ColorConstants.white,
                borderRadius: BorderRadius.circular(Dimensions.px16),
              ),
              child: Row(
                children: [
                  Container(
                    width: Dimensions.px40,
                    height: Dimensions.px40,
                    decoration: BoxDecoration(
                      color: ColorConstants.dootxDarkText,
                      borderRadius: BorderRadius.circular(Dimensions.px8),
                    ),
                    child: const Icon(
                      Icons.schedule,
                      color: ColorConstants.white,
                    ),
                  ),
                  const SizedBox(width: Dimensions.px12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2 km away',
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px18,
                            color: ColorConstants.dootxDarkText,
                          ),
                        ),
                        Text(
                          'Est. Arrival: 14:30 PM (15 mins)',
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px12,
                            color: ColorConstants.dootxTextGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.px10,
                      vertical: Dimensions.px4,
                    ),
                    decoration: BoxDecoration(
                      color: ColorConstants.dootxChipSelected,
                      borderRadius: BorderRadius.circular(Dimensions.px20),
                    ),
                    child: Text(
                      'On Time',
                      style: AppTextStyles.mediumText(
                        fontSize: Dimensions.px11,
                        color: ColorConstants.dootxBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_shipping,
                    size: 48,
                    color: ColorConstants.dootxBrown,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Live • 68 km/h',
                    style: AppTextStyles.mediumText(
                      fontSize: Dimensions.px13,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                  Text(
                    '$pickup → $drop',
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              Dimensions.px20,
              Dimensions.px16,
              Dimensions.px20,
              Dimensions.px24,
            ),
            decoration: const BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Dimensions.px24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 10,
                      color: ColorConstants.dootxOrange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Current: Near Manesar, NH-48',
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px13,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstants.dootxFieldBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('55 km/h'),
                    ),
                  ],
                ),
                const SizedBox(height: Dimensions.px16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: Dimensions.px24,
                      backgroundColor: ColorConstants.dootxFieldBg,
                      child: Text(driverName[0]),
                    ),
                    const SizedBox(width: Dimensions.px12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            driverName,
                            style: AppTextStyles.boldText(
                              fontSize: Dimensions.px16,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                          Text(
                            vehicle,
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.dootxTextGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text('4.8 ★'),
                  ],
                ),
                const SizedBox(height: Dimensions.px16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Action(Icons.call_outlined, 'Call'),
                    _Action(Icons.chat_bubble_outline, 'Chat'),
                    _Action(Icons.ios_share_outlined, 'Share Trip'),
                  ],
                ),
                const SizedBox(height: Dimensions.px16),
                CustomButton(
                  label: isDriverMode
                      ? 'Mark Pickup complete'
                      : 'View Full Route Details',
                  btnColor: ColorConstants.dootxBrown,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px52,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Action(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: ColorConstants.dootxFieldBg,
          child: Icon(icon, color: ColorConstants.dootxDarkText),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.regularText(
            fontSize: Dimensions.px11,
            color: ColorConstants.dootxTextGray,
          ),
        ),
      ],
    );
  }
}
