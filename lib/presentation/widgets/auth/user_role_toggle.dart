import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/enums/user_role_enum.dart';

class UserRoleToggle extends StatelessWidget {
  final UserRole selectedRole;
  final ValueChanged<UserRole> onChanged;

  const UserRoleToggle({
    super.key,
    required this.selectedRole,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.px4),
      decoration: BoxDecoration(
        color: ColorConstants.dootxFieldBg,
        borderRadius: BorderRadius.circular(Dimensions.px12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: 'Customer',
              isSelected: selectedRole == UserRole.customer,
              onTap: () => onChanged(UserRole.customer),
            ),
          ),
          Expanded(
            child: _Segment(
              label: 'Driver',
              isSelected: selectedRole == UserRole.driver,
              onTap: () => onChanged(UserRole.driver),
            ),
          ),
          Expanded(
            child: _Segment(
              label: 'Fleet',
              isSelected: selectedRole == UserRole.fleetOwner,
              onTap: () => onChanged(UserRole.fleetOwner),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: Dimensions.px12),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstants.white : ColorConstants.transparent,
          borderRadius: BorderRadius.circular(Dimensions.px10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ColorConstants.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: isSelected
              ? AppTextStyles.boldText(
                  fontSize: Dimensions.px12,
                  color: ColorConstants.dootxDarkText,
                )
              : AppTextStyles.regularText(
                  fontSize: Dimensions.px12,
                  color: ColorConstants.dootxTextGray,
                ),
        ),
      ),
    );
  }
}
