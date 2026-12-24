import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/enums/user_role_enum.dart';

class RoleSelectCard extends StatelessWidget {
  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleSelectCard({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    switch (role) {
      case UserRole.customer:
        return Icons.shopping_bag_outlined;
      case UserRole.driver:
        return Icons.local_shipping_outlined;
      case UserRole.fleetOwner:
        return Icons.apartment_outlined;
    }
  }

  String get _title {
    switch (role) {
      case UserRole.customer:
        return StringConstants.iAmCustomer;
      case UserRole.driver:
        return StringConstants.iAmDriverOwner;
      case UserRole.fleetOwner:
        return StringConstants.iAmFleetOwner;
    }
  }

  String get _desc {
    switch (role) {
      case UserRole.customer:
        return StringConstants.iAmCustomerDesc;
      case UserRole.driver:
        return StringConstants.iAmDriverOwnerDesc;
      case UserRole.fleetOwner:
        return StringConstants.iAmFleetOwnerDesc;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(Dimensions.px16),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(Dimensions.px12),
          border: Border.all(
            color: isSelected
                ? ColorConstants.dootxOrange
                : ColorConstants.dootxBorderGray,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: Dimensions.px40,
              height: Dimensions.px40,
              decoration: BoxDecoration(
                color: ColorConstants.dootxFieldBg,
                borderRadius: BorderRadius.circular(Dimensions.px10),
              ),
              child: Icon(
                _icon,
                color: ColorConstants.dootxDarkText,
                size: Dimensions.px22,
              ),
            ),
            const SizedBox(width: Dimensions.px12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px15,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px4),
                  Text(
                    _desc,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.dootxTextGray,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Dimensions.px8),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? ColorConstants.dootxOrange
                  : ColorConstants.dootxMutedGray,
              size: Dimensions.px22,
            ),
          ],
        ),
      ),
    );
  }
}
