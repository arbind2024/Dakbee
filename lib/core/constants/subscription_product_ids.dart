/// Google Play product IDs (Play Console).
class SubscriptionProductIds {
  // Subscription plans
  static const String infinitePlan = 'infinite_plan';
  static const String selectPlan = 'select_plan';

  // Boost plans (non-consumable or consumable? Let's check!)
  static const String boost1 = 'boost_1';
  static const String boost3 = 'boost_3';
  static const String boost5 = 'boost_5';

  // Super like plans
  static const String superLike3 = 'superlikes_3';
  static const String superLike1 = 'superlike_1';
  static const String superLike5 = 'superlike_5';

  static const Set<String> all = {
    infinitePlan,
    selectPlan,
    boost1,
    boost3,
    boost5,
    superLike3,
    superLike1,
    superLike5,
  };

  static String? forBackendPlanName(String? displayName) {
    final name = (displayName ?? '').toLowerCase().trim();
    if (name.contains('infinite')) return infinitePlan;
    if (name.contains('select')) return selectPlan;
    if (name.contains('boost 1') || name.contains('boost1')) return boost1;
    if (name.contains('boost 3') || name.contains('boost3')) return boost3;
    if (name.contains('boost 5') || name.contains('boost5')) return boost5;
    if (name.contains('superlike 3') || name.contains('superlike3'))
      return superLike3;
    if (name.contains('superlike 1') || name.contains('superlike1'))
      return superLike1;
    if (name.contains('superlike 5') || name.contains('superlikes5'))
      return superLike5;
    return null;
  }

  static String displayTitle(String productId) {
    switch (productId) {
      case infinitePlan:
        return 'Infinite';
      case selectPlan:
        return 'Select';
      case boost1:
        return 'Boost 1';
      case boost3:
        return 'Boost 3';
      case boost5:
        return 'Boost 5';
      case superLike3:
        return 'Super Like 3';
      case superLike1:
        return 'Super Like 1';
      case superLike5:
        return 'Super Like 5';
      default:
        return productId;
    }
  }

  static int getBoostCount(String productId) {
    switch (productId) {
      case boost1:
        return 1;
      case boost3:
        return 3;
      case boost5:
        return 5;
      default:
        return 0;
    }
  }

  static int getSuperLikeCount(String productId) {
    switch (productId) {
      case superLike3:
        return 3;
      case superLike1:
        return 1;
      case superLike5:
        return 5;
      default:
        return 0;
    }
  }
}
