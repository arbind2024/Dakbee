import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/constants/icon_constants.dart';

class DaakBeeLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final bool showNameBeside;
  final bool showNameBelow;
  final MainAxisAlignment alignment;
  final bool useBrandColor;

  const DaakBeeLogo({
    super.key,
    this.iconSize = Dimensions.px48,
    this.fontSize = Dimensions.px28,
    this.showNameBeside = true,
    this.showNameBelow = false,
    this.alignment = MainAxisAlignment.center,
    this.useBrandColor = false,
  });

  Widget get _logo {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Dimensions.px12),
      child: Image.asset(
        IconConstants.appIcon,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: ColorConstants.dootxOrange,
            borderRadius: BorderRadius.circular(Dimensions.px12),
          ),
          child: Icon(
            Icons.local_shipping_rounded,
            size: iconSize * 0.55,
            color: ColorConstants.white,
          ),
        ),
      ),
    );
  }

  Widget get _title {
    return Text(
      StringConstants.appTitle,
      style: useBrandColor
          ? GoogleFonts.libreBaskerville(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: ColorConstants.dootxOrangeDark,
            )
          : AppTextStyles.boldText(
              fontSize: fontSize,
              color: ColorConstants.dootxDarkText,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!showNameBeside && !showNameBelow) return _logo;

    if (showNameBelow) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showNameBeside)
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: alignment,
              children: [
                _logo,
                const SizedBox(width: Dimensions.px12),
                _title,
              ],
            )
          else ...[
            _logo,
            const SizedBox(height: Dimensions.px12),
            _title,
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment,
      children: [
        _logo,
        const SizedBox(width: Dimensions.px12),
        _title,
      ],
    );
  }
}
