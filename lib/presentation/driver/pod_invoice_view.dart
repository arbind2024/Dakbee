import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';

class PodInvoiceView extends StatelessWidget {
  final String tripId;
  final String pickup;
  final String drop;
  final String price;

  const PodInvoiceView({
    super.key,
    required this.tripId,
    required this.pickup,
    required this.drop,
    required this.price,
  });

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
          StringConstants.podAndInvoice,
          style: AppTextStyles.boldText(
            fontSize: Dimensions.px18,
            color: ColorConstants.dootxDarkText,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Dimensions.px20),
        children: [
          Container(
            padding: const EdgeInsets.all(Dimensions.px16),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TRIP ID',
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px11,
                        color: ColorConstants.dootxTextGray,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstants.dootxTealSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 14,
                            color: ColorConstants.dootxTeal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Delivered',
                            style: AppTextStyles.mediumText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.dootxTealDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(
                  tripId,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px20,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
                const SizedBox(height: Dimensions.px12),
                _RouteDot(label: pickup, filled: true),
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 2,
                  height: 16,
                  color: ColorConstants.dootxBorderGray,
                ),
                _RouteDot(label: drop, filled: false),
                const SizedBox(height: Dimensions.px12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Dimensions.px12),
                  decoration: BoxDecoration(
                    color: ColorConstants.dootxFieldBg,
                    borderRadius: BorderRadius.circular(Dimensions.px10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        color: ColorConstants.dootxBrown,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'MH 04 AB 1234 • 32ft MXL',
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
          ),
          const SizedBox(height: Dimensions.px12),
          _SectionCard(
            icon: Icons.description_outlined,
            title: StringConstants.proofOfDelivery,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringConstants.uploadSignedLr,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
                const SizedBox(height: Dimensions.px12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.px28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.px12),
                    border: Border.all(
                      color: ColorConstants.dootxBorderGray,
                      style: BorderStyle.solid,
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        color: ColorConstants.dootxMutedGray,
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        StringConstants.tapToUploadPhoto,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      Text(
                        StringConstants.uploadHintJpg,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px12),
          _SectionCard(
            icon: Icons.draw_outlined,
            title: StringConstants.receiverSignature,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringConstants.digitalSignatureHint,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
                const SizedBox(height: Dimensions.px12),
                Container(
                  height: Dimensions.px120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ColorConstants.dootxFieldBg,
                    borderRadius: BorderRadius.circular(Dimensions.px12),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Text(
                          StringConstants.signHere,
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px16,
                            color: ColorConstants.dootxMutedGray,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 8,
                        child: Text(
                          StringConstants.clear,
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px13,
                            color: ColorConstants.dootxBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px12),
          _SectionCard(
            icon: Icons.receipt_long_outlined,
            title: StringConstants.fareSummary,
            child: Column(
              children: [
                _FareRow(label: StringConstants.baseFreight, value: '₹ 45,000'),
                _FareRow(
                  label: StringConstants.advanceReceived,
                  value: '- ₹ 10,000',
                ),
                _FareRow(label: StringConstants.tollCharges, value: '₹ 2,500'),
                const Divider(height: 24),
                Row(
                  children: [
                    Text(
                      StringConstants.totalBalanceDue,
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px15,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹ 37,500',
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px18,
                        color: ColorConstants.dootxBrown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Dimensions.px12),
                OutlinedButton.icon(
                  onPressed: () {
                    AppHelper.showSnackBar(message: 'Invoice downloaded');
                  },
                  icon: const Icon(Icons.download_outlined),
                  label: Text(StringConstants.downloadInvoice),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ColorConstants.dootxBrown,
                    side: const BorderSide(color: ColorConstants.dootxBrown),
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.px10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton(
            onPressed: () {
              AppHelper.showSnackBar(message: 'POD submitted. Payment requested.');
              RoutingHelper.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstants.dootxBrown,
              foregroundColor: ColorConstants.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.px12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  StringConstants.submitPodRequestPayment,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px15,
                    color: ColorConstants.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteDot extends StatelessWidget {
  final String label;
  final bool filled;

  const _RouteDot({required this.label, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? ColorConstants.dootxBrown : null,
            border: filled
                ? null
                : Border.all(color: ColorConstants.dootxBrown, width: 2),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTextStyles.mediumText(
            fontSize: Dimensions.px14,
            color: ColorConstants.dootxDarkText,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px16),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ColorConstants.dootxBrown, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px16,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.px10),
          child,
        ],
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  final String label;
  final String value;

  const _FareRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.px8),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px13,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.mediumText(
              fontSize: Dimensions.px13,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}
