class ImageConstants {
  static const String splashImage = 'assets/images/splash.png';
  static const String bridgeAppLogo = 'assets/icons/bridge_logo.png';
  static const String bridgeAppLogoSvg = 'assets/icons/bridge_logo.svg';
  static const String appLogo = 'assets/icons/app_logo.png';
  static const String fingerprintShield =
      'assets/images/fingerprint_shield.png';
  static const String noTagImage = 'assets/images/no_tag_image.png';
  static const String tagCar = 'assets/icons/car.png';
  static const String tagGadget = 'assets/icons/gadget.png';
  static const String tagBag = 'assets/icons/bag.png';
  static const String halfCar = 'assets/icons/half_car.png';
  static const String halfGadget = 'assets/icons/half_gadget.png';
  static const String halfBag = 'assets/icons/half_bag.png';

  static const String navDashboard = 'assets/icons/dashboard.png';
  static const String navMyTags = 'assets/icons/my-tags-filled.png';
  static const String navAlerts = 'assets/icons/alerts-filled.png';
  static const String navProfile = 'assets/icons/profile-filled.png';

  static String tagCategoryImage(String category) {
    switch (category) {
      case 'gadget':
        return tagGadget;
      case 'bag':
        return tagBag;
      case 'vehicle':
      default:
        return tagCar;
    }
  }

  static String tagCategoryHalfImage(String category) {
    switch (category) {
      case 'gadget':
        return halfGadget;
      case 'bag':
        return halfBag;
      case 'vehicle':
      default:
        return halfCar;
    }
  }
}
