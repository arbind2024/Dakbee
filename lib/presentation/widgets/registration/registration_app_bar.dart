import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/constants/icon_constants.dart';
import '../../../core/enums/user_role_enum.dart';
import '../../../core/helper/app_helper.dart';
import '../../../core/helper/routing_helper.dart';
import '../../shared/notifications_view.dart';

class RegistrationAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool showBack;
  final bool showHelp;
  final bool showNotification;
  final VoidCallback? onBack;

  const RegistrationAppBar({
    super.key,
    this.showBack = true,
    this.showHelp = true,
    this.showNotification = false,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ColorConstants.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: showBack
          ? IconButton(
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: const Icon(
                Icons.arrow_back,
                color: ColorConstants.dootxDarkText,
              ),
            )
          : const SizedBox.shrink(),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.px6),
            child: Image.asset(
              IconConstants.appIcon,
              width: Dimensions.px24,
              height: Dimensions.px24,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.local_shipping_rounded,
                color: ColorConstants.dootxOrange,
                size: Dimensions.px22,
              ),
            ),
          ),
          const SizedBox(width: Dimensions.px8),
          Text(
            StringConstants.appTitle,
            style: GoogleFonts.libreBaskerville(
              fontSize: Dimensions.px20,
              fontWeight: FontWeight.w700,
              color: ColorConstants.dootxOrangeDark,
            ),
          ),
        ],
      ),
      actions: [
        if (showNotification)
          IconButton(
            onPressed: () {
              RoutingHelper.pushToScreen(
                screen: const NotificationsView(
                  audience: 'all',
                  role: UserRole.customer,
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        if (showHelp)
          IconButton(
            onPressed: () {
              AppHelper.showSnackBar(
                message: 'Help & support coming soon',
              );
            },
            icon: Container(
              width: Dimensions.px28,
              height: Dimensions.px28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ColorConstants.dootxBorderGray),
              ),
              child: const Icon(
                Icons.question_mark_rounded,
                size: Dimensions.px16,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ),
        const SizedBox(width: Dimensions.px4),
      ],
    );
  }
}
