import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/mock_logistics_data.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'booking_summary_view.dart';

class OffersView extends StatelessWidget {
  final String pickup;
  final String drop;

  const OffersView({
    super.key,
    required this.pickup,
    required this.drop,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      appBar: const RegistrationAppBar(showNotification: true, showHelp: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.px16,
          Dimensions.px8,
          Dimensions.px16,
          Dimensions.px24,
        ),
        children: [
          Text(
            '${MockLogisticsData.offers.length} ${StringConstants.offersReceived}',
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px22,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          const SizedBox(height: Dimensions.px4),
          Text(
            '$pickup → $drop',
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px14,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          const SizedBox(height: Dimensions.px16),
          ...MockLogisticsData.offers.map(
            (offer) => Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.px12),
              child: Container(
                padding: const EdgeInsets.all(Dimensions.px14),
                decoration: BoxDecoration(
                  color: ColorConstants.white,
                  borderRadius: BorderRadius.circular(Dimensions.px16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: Dimensions.px24,
                          backgroundColor: ColorConstants.dootxFieldBg,
                          child: Text(offer.name[0]),
                        ),
                        const SizedBox(width: Dimensions.px10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      offer.name,
                                      style: AppTextStyles.boldText(
                                        fontSize: Dimensions.px15,
                                        color: ColorConstants.dootxDarkText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F7F5),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      StringConstants.verified,
                                      style: AppTextStyles.mediumText(
                                        fontSize: Dimensions.px10,
                                        color: ColorConstants.dootxSuccessDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${offer.trips}  •  ★ ${offer.rating}',
                                style: AppTextStyles.regularText(
                                  fontSize: Dimensions.px12,
                                  color: ColorConstants.dootxTextGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.px12),
                    Container(
                      padding: const EdgeInsets.all(Dimensions.px12),
                      decoration: BoxDecoration(
                        color: ColorConstants.dullWhite,
                        borderRadius: BorderRadius.circular(Dimensions.px10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              offer.vehicle,
                              style: AppTextStyles.mediumText(
                                fontSize: Dimensions.px12,
                                color: ColorConstants.dootxDarkText,
                              ),
                            ),
                          ),
                          const Icon(Icons.schedule, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            offer.eta,
                            style: AppTextStyles.mediumText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Dimensions.px12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                StringConstants.offerPrice,
                                style: AppTextStyles.regularText(
                                  fontSize: Dimensions.px11,
                                  color: ColorConstants.dootxTextGray,
                                ),
                              ),
                              Text(
                                offer.price,
                                style: AppTextStyles.boldText(
                                  fontSize: Dimensions.px20,
                                  color: ColorConstants.dootxDarkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _RoundIcon(Icons.chat_bubble_outline, () {}),
                        const SizedBox(width: 8),
                        _RoundIcon(Icons.call_outlined, () {}),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: Dimensions.px130,
                          child: CustomButton(
                            label: StringConstants.acceptOffer,
                            btnColor: ColorConstants.dootxOrange,
                            borderRadius: Dimensions.px10,
                            height: Dimensions.px44,
                            onTap: () {
                              RoutingHelper.pushToScreen(
                                screen: BookingSummaryView(
                                  pickup: pickup,
                                  drop: drop,
                                  truck: TruckListing(
                                    name: offer.vehicle,
                                    driver: offer.name,
                                    rating: offer.rating,
                                    price: offer.price,
                                    distance: 'Nearby',
                                    eta: offer.eta,
                                    capacity: '1.5 Ton',
                                    body: 'Open',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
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

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIcon(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: Dimensions.px40,
        height: Dimensions.px40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ColorConstants.dootxBorderGray),
        ),
        child: Icon(icon, size: 18, color: ColorConstants.dootxDarkText),
      ),
    );
  }
}
