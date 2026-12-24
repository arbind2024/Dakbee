import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/models/app_location.dart';
import 'location_picker_sheet.dart';

class LocationInputField extends StatelessWidget {
  final String? label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String pickerTitle;
  final bool requiredField;
  final Color iconColor;
  final ValueChanged<AppLocation>? onLocationSelected;
  final VoidCallback? onChanged;

  const LocationInputField({
    super.key,
    this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.pickerTitle,
    this.requiredField = false,
    this.iconColor = ColorConstants.dootxMutedGray,
    this.onLocationSelected,
    this.onChanged,
  });

  Future<void> _openPicker(BuildContext context) async {
    final selected = await showLocationPickerSheet(
      context,
      title: pickerTitle,
    );
    if (selected == null) return;
    controller.text = selected.displayName;
    onLocationSelected?.call(selected);
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              text: label,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px12,
                color: ColorConstants.dootxTextGray,
              ),
              children: [
                if (requiredField)
                  TextSpan(
                    text: ' *',
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.b2cErrorRed,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.px8),
        ],
        GestureDetector(
          onTap: () => _openPicker(context),
          child: AbsorbPointer(
            child: TextField(
              controller: controller,
              readOnly: true,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px14,
                color: ColorConstants.dootxDarkText,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.regularText(
                  fontSize: Dimensions.px14,
                  color: ColorConstants.dootxMutedGray,
                ),
                prefixIcon: Icon(
                  icon,
                  size: Dimensions.px20,
                  color: iconColor,
                ),
                suffixIcon: const Icon(
                  Icons.chevron_right_rounded,
                  color: ColorConstants.dootxMutedGray,
                ),
                filled: true,
                fillColor: ColorConstants.dootxFieldBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.px14,
                  vertical: Dimensions.px14,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.px12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.px12),
                  borderSide: const BorderSide(
                    color: ColorConstants.dootxOrange,
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Future<AppLocation?> pickAppLocation(
  BuildContext context, {
  required String title,
}) {
  return showLocationPickerSheet(context, title: title);
}
