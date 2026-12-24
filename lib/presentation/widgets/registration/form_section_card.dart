import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class FormSectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final List<Widget> children;

  const FormSectionCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.px16),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px14),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: ColorConstants.dootxBorderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: Dimensions.px18,
                  color: ColorConstants.dootxOrange,
                ),
                const SizedBox(width: Dimensions.px8),
              ],
              Text(
                title,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px15,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.px14),
          ..._withGaps(children),
        ],
      ),
    );
  }

  List<Widget> _withGaps(List<Widget> items) {
    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i != items.length - 1) {
        result.add(const SizedBox(height: Dimensions.px14));
      }
    }
    return result;
  }
}
