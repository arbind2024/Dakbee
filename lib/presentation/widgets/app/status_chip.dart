import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/models/fleet_booking_models.dart';

class BookingStatusChip extends StatelessWidget {
  final BookingStatus status;

  const BookingStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    switch (status) {
      case BookingStatus.pending:
        bg = ColorConstants.dootxWarningSoft;
        fg = ColorConstants.dootxBrown;
      case BookingStatus.confirmed:
      case BookingStatus.accepted:
      case BookingStatus.assigned:
        bg = ColorConstants.dootxChipSelected;
        fg = ColorConstants.dootxOrangeDark;
      case BookingStatus.rebook:
        bg = ColorConstants.dootxWarningSoft;
        fg = ColorConstants.dootxBrown;
      case BookingStatus.pickup:
      case BookingStatus.ongoing:
        bg = ColorConstants.dootxDarkText;
        fg = ColorConstants.white;
      case BookingStatus.completed:
        bg = const Color(0xFFE8F5E9);
        fg = ColorConstants.b2cSuccessGreen;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        bg = ColorConstants.dootxDangerSoft;
        fg = ColorConstants.persianRed;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.mediumText(fontSize: Dimensions.px11, color: fg),
      ),
    );
  }
}
