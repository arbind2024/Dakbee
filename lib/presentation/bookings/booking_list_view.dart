import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/repository/app_repository.dart';
import '../../core/services/app_booking_store.dart';
import '../../core/utils/data_state.dart';
import '../widgets/app/empty_state.dart';
import '../widgets/app/status_chip.dart';
import '../widgets/app/store_scope.dart';
import 'booking_details_view.dart';

class BookingListView extends StatefulWidget {
  final UserRole role;
  final BookingStatus? status;
  final List<BookingStatus>? statuses;
  final bool embedded;
  final String title;

  const BookingListView({
    super.key,
    required this.role,
    this.status,
    this.statuses,
    this.embedded = false,
    this.title = 'Bookings',
  });

  @override
  State<BookingListView> createState() => _BookingListViewState();
}

class _BookingListViewState extends State<BookingListView> {
  bool _loading = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    if (widget.role == UserRole.customer || widget.role == UserRole.driver) {
      _loading = true;
      _loadBookings();
    }
  }

  Future<void> _loadBookings() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final userId = (await SharedPrefHelper.getString(
        SharedPrefs.userId,
      ))?.trim();
      if (userId == null || userId.isEmpty) {
        throw StateError('Your account ID is missing. Please sign in again.');
      }

      final result = await injector<AppRepository>().getBookingsByUserId(
        userId: userId,
      );
      if (result is DataFailed<Map<String, dynamic>>) {
        throw StateError(result.error ?? 'Could not load your bookings.');
      }

      final response = result.data;
      final rows = response?['data'];
      if (response == null || rows is! List) {
        final message = response?['message']?.toString();
        throw FormatException(
          message?.isNotEmpty == true
              ? message!
              : 'Booking response did not contain a data list.',
        );
      }

      final bookings = rows
          .whereType<Map>()
          .map((row) => AppBooking.fromApi(Map<String, dynamic>.from(row)))
          .toList();
      injector<AppBookingStore>().replaceBookingsFromApi(bookings);
    } catch (error) {
      if (mounted) {
        setState(
          () => _loadError = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BookingStoreBuilder(
      builder: (context, store) {
        var items = widget.role == UserRole.driver
            ? store.driverInbox()
            : store.bookings;
        if (widget.statuses != null) {
          items = items
              .where((b) => widget.statuses!.contains(b.status))
              .toList();
        } else if (widget.status != null) {
          items = items.where((b) => b.status == widget.status).toList();
        }
        if (widget.role == UserRole.driver && widget.status == null) {
          items = store.bookings;
        }
        final body = _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_loadError!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loadBookings,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            : items.isEmpty
            ? EmptyStateView(
                icon: Icons.local_shipping_outlined,
                title: 'No bookings yet',
                message: widget.role == UserRole.customer
                    ? 'Search a vehicle and confirm a booking to see it here.'
                    : 'New customer bookings will appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final trip = items[index];
                  return _BookingTile(
                    booking: trip,
                    onTap: () {
                      RoutingHelper.pushToScreen(
                        screen: BookingDetailsView(
                          bookingId: trip.id,
                          role: widget.role,
                        ),
                      );
                    },
                  );
                },
              );
        if (widget.embedded) return body;
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  widget.title,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px24,
                    color: ColorConstants.dootxDarkText,
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _BookingTile extends StatelessWidget {
  final AppBooking booking;
  final VoidCallback onTap;

  const _BookingTile({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.route,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px15,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                ),
                BookingStatusChip(status: booking.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.id} • ${booking.date} • ${booking.vehicleType}',
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px12,
                color: ColorConstants.dootxTextGray,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              booking.price,
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px16,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
