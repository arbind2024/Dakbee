import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class ChoiceChipGroup extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final bool darkSelected;

  const ChoiceChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.darkSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Dimensions.px8,
      runSpacing: Dimensions.px8,
      children: options.map((option) {
        final isSelected = selected == option;
        return GestureDetector(
          onTap: () => onSelected(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.px14,
              vertical: Dimensions.px10,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? (darkSelected
                        ? ColorConstants.dootxDarkText
                        : ColorConstants.dootxOrange.withValues(alpha: 0.12))
                  : ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px20),
              border: Border.all(
                color: isSelected
                    ? (darkSelected
                          ? ColorConstants.dootxDarkText
                          : ColorConstants.dootxOrange)
                    : ColorConstants.dootxBorderGray,
              ),
            ),
            child: Text(
              option,
              style: AppTextStyles.mediumText(
                fontSize: Dimensions.px12,
                color: isSelected
                    ? (darkSelected
                          ? ColorConstants.white
                          : ColorConstants.dootxOrangeDark)
                    : ColorConstants.dootxTextGray,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
