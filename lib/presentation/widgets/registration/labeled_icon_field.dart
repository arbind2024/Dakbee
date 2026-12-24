import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/constant_imports.dart';

class LabeledIconField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final String? errorText;

  const LabeledIconField({
    super.key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.onChanged,
    this.maxLines = 1,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label.replaceAll(' *', ''),
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px12,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              if (label.contains('*'))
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
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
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
            prefixIcon: prefixIcon == null
                ? null
                : Icon(
                    prefixIcon,
                    size: Dimensions.px20,
                    color: ColorConstants.dootxMutedGray,
                  ),
            suffixIcon: suffix,
            errorText: errorText,
            filled: true,
            fillColor: ColorConstants.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Dimensions.px14,
              vertical: Dimensions.px14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.px10),
              borderSide: const BorderSide(
                color: ColorConstants.dootxBorderGray,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Dimensions.px10),
              borderSide: const BorderSide(
                color: ColorConstants.dootxOrange,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
