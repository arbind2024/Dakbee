import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../widgets/app/shell_chrome.dart';

class KycVerificationView extends StatelessWidget {
  final UserRole role;

  const KycVerificationView({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.alabaster,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Dimensions.px24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: RoutingHelper.pop,
                  icon: const Icon(Icons.arrow_back),
                ),
                const Expanded(
                  child: BrandHeader(avatarLetter: 'U'),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: ColorConstants.dootxOrange,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        StringConstants.trustAndSecurity,
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px13,
                          color: ColorConstants.dootxOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    StringConstants.kycVerification,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px26,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    StringConstants.kycSubtitle,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px13,
                      color: ColorConstants.dootxTextGray,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatusPill(
                          label: '50% ${StringConstants.percentDone}',
                          color: ColorConstants.dootxFieldBg,
                          textColor: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatusPill(
                          label: '● ${StringConstants.actionRequired}',
                          color: ColorConstants.dootxWarningSoft,
                          textColor: ColorConstants.dootxOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _DocCard(
                    title: 'Aadhar Card',
                    subtitle: 'XXXX-XXXX-8921',
                    status: 'Verified',
                    statusColor: ColorConstants.laPalma,
                    actionLabel: StringConstants.view,
                    actionFilled: false,
                  ),
                  const _DocCard(
                    title: 'Driving License',
                    subtitle: 'Submitted on Oct 24, 2023.',
                    status: StringConstants.underReview,
                    statusColor: ColorConstants.dootxOrange,
                    actionLabel: null,
                  ),
                  const _DocCard(
                    title: 'Vehicle RC',
                    subtitle: 'Registration Certificate.',
                    status: StringConstants.required,
                    statusColor: ColorConstants.persianRed,
                    actionLabel: StringConstants.uploadRcDocument,
                    actionFilled: true,
                  ),
                  const _DocCard(
                    title: 'PAN Card',
                    subtitle: 'Financial Verification.',
                    status: StringConstants.required,
                    statusColor: ColorConstants.persianRed,
                    actionLabel: StringConstants.selectFile,
                    actionFilled: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTextStyles.boldText(
          fontSize: Dimensions.px13,
          color: textColor,
        ),
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final Color statusColor;
  final String? actionLabel;
  final bool actionFilled;

  const _DocCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusColor,
    this.actionLabel,
    this.actionFilled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.px12),
      padding: const EdgeInsets.all(Dimensions.px14),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px14),
        border: Border.all(color: ColorConstants.dootxBorderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px15,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
              ),
              Icon(
                status == 'Verified'
                    ? Icons.check_circle
                    : status == StringConstants.underReview
                        ? Icons.circle
                        : Icons.error_outline,
                size: status == StringConstants.underReview ? 10 : 18,
                color: statusColor,
              ),
              const SizedBox(width: 6),
              Text(
                status,
                style: AppTextStyles.mediumText(
                  fontSize: Dimensions.px12,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px13,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            if (actionFilled)
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.dootxDarkText,
                  foregroundColor: ColorConstants.white,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              )
            else if (actionLabel == StringConstants.view)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  actionLabel!.toUpperCase(),
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxOrange,
                  ),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.insert_drive_file_outlined, size: 18),
                label: Text(actionLabel!),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorConstants.dootxDarkText,
                  side: const BorderSide(color: ColorConstants.dootxBorderGray),
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: ColorConstants.dootxFieldBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
