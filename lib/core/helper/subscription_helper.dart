/// Returns true when the user has an active paid subscription (no swipe ads).
bool hasActivePaidSubscription(Map<String, dynamic>? data) {
  if (data == null || data.isEmpty) return false;

  final raw = data['subscription'];
  final name = (raw ?? '').toString().toLowerCase().trim();
  if (name.isEmpty || name == 'free' || name.contains('free plan')) {
    return false;
  }

  if (data['cancelledAtPeriodEnd'] == true) return false;

  final status = (data['subscriptionPaymentStatus'] ?? '')
      .toString()
      .toLowerCase();
  if (status.isEmpty) return true;
  return status == 'completed' ||
      status == 'active' ||
      status == 'paid' ||
      status == 'succeeded';
}

/// Free-plan users see interstitial ads between swipes.
bool shouldShowSwipeAds(Map<String, dynamic>? data) =>
    !hasActivePaidSubscription(data);
