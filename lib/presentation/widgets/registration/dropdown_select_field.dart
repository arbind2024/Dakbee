import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class DropdownSelectField extends StatelessWidget {
  final String label;
  final String value;
  final String placeholder;
  final IconData? prefixIcon;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final String? errorText;

  const DropdownSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.options,
    required this.onSelected,
    this.prefixIcon,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.regularText(
            fontSize: Dimensions.px12,
            color: ColorConstants.dootxTextGray,
          ),
        ),
        const SizedBox(height: Dimensions.px8),
        InkWell(
          onTap: () async {
            final selected = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: ColorConstants.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Dimensions.px16),
                ),
              ),
              builder: (ctx) {
                return SafeArea(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: Dimensions.px12),
                        Container(
                          width: Dimensions.px40,
                          height: Dimensions.px4,
                          decoration: BoxDecoration(
                            color: ColorConstants.dootxBorderGray,
                            borderRadius: BorderRadius.circular(Dimensions.px4),
                          ),
                        ),
                        const SizedBox(height: Dimensions.px12),
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final option = options[index];
                              return ListTile(
                                title: Text(
                                  option,
                                  style: AppTextStyles.regularText(
                                    fontSize: Dimensions.px15,
                                    color: ColorConstants.dootxDarkText,
                                  ),
                                ),
                                trailing: option == value
                                    ? const Icon(
                                        Icons.check,
                                        color: ColorConstants.dootxOrange,
                                      )
                                    : null,
                                onTap: () => Navigator.pop(ctx, option),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: Dimensions.px8),
                      ],
                    ),
                  ),
                );
              },
            );
            if (selected != null) onSelected(selected);
          },
          borderRadius: BorderRadius.circular(Dimensions.px10),
          child: Container(
            height: Dimensions.px52,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.px12),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(Dimensions.px10),
              border: Border.all(
                color: errorText == null
                    ? ColorConstants.dootxBorderGray
                    : ColorConstants.b2cErrorRed,
              ),
            ),
            child: Row(
              children: [
                if (prefixIcon != null) ...[
                  Icon(
                    prefixIcon,
                    size: Dimensions.px20,
                    color: ColorConstants.dootxMutedGray,
                  ),
                  const SizedBox(width: Dimensions.px10),
                ],
                Expanded(
                  child: Text(
                    hasValue ? value : placeholder,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: hasValue
                          ? ColorConstants.dootxDarkText
                          : ColorConstants.dootxMutedGray,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: ColorConstants.dootxMutedGray,
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: Dimensions.px4),
          Text(
            errorText!,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px11,
              color: ColorConstants.b2cErrorRed,
            ),
          ),
        ],
      ],
    );
  }
}
