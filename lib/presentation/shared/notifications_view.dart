import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../bookings/booking_details_view.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/store_scope.dart';
import '../widgets/registration/registration_app_bar.dart';

class NotificationsView extends StatelessWidget {
  final String audience;
  final UserRole role;

  const NotificationsView({
    super.key,
    required this.audience,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        final items = store.noticesFor(audience);
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: const RegistrationAppBar(showHelp: false),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        StringConstants.notifications,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px22,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => store.markAllRead(audience),
                      child: const Text('Mark all read'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.notifications_none,
                        title: 'No notifications',
                        message: 'Booking updates will show up here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final n = items[index];
                          return ListTile(
                            onTap: () {
                              store.markNoticeRead(n.id);
                              if (n.bookingId != null) {
                                RoutingHelper.pushToScreen(
                                  screen: BookingDetailsView(
                                    bookingId: n.bookingId!,
                                    role: role,
                                  ),
                                );
                              }
                            },
                            tileColor: ColorConstants.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: n.read
                                  ? ColorConstants.dootxFieldBg
                                  : ColorConstants.dootxChipSelected,
                              child: Icon(
                                Icons.notifications_outlined,
                                color: n.read
                                    ? ColorConstants.dootxMutedGray
                                    : ColorConstants.dootxOrange,
                              ),
                            ),
                            title: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              n.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              n.time,
                              style: AppTextStyles.regularText(
                                fontSize: Dimensions.px11,
                                color: ColorConstants.dootxMutedGray,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
