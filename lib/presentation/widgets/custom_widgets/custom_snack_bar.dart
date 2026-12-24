import 'package:flutter/material.dart';

import '../../../core/constants/app_text_style.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/constants/dimension_constants.dart';

class CustomSnackBar extends StatelessWidget {
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;

  const CustomSnackBar.success({super.key, required this.message})
    : backgroundColor = ColorConstants.b2cTeal,
      textColor = ColorConstants.b2cDarkText,
      icon = Icons.check_circle_outline;


  const CustomSnackBar.error({super.key, required this.message})
    : backgroundColor = ColorConstants.b2cErrorRed,
      textColor = ColorConstants.white,
      icon = Icons.error_outline;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Dimensions.px16,
        vertical: Dimensions.px16,
      ),
      padding: const EdgeInsets.all(Dimensions.px16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimensions.px8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: Dimensions.px24),
          const SizedBox(width: Dimensions.px12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.mediumText(
                fontSize: Dimensions.px14,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
