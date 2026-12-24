import 'package:flutter/material.dart';

import '../../../core/di/injector.dart';
import '../../../core/services/app_booking_store.dart';

class BookingStoreBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, AppBookingStore store) builder;

  const BookingStoreBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final store = injector<AppBookingStore>();
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => builder(context, store),
    );
  }
}
