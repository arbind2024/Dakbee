class SharedPrefs {
  static const String isLoggedIn = 'isLoggedIn';
  static const String isProfileCompleted = 'isProfileCompleted';
  static const String isOnboardingCompleted = 'isOnboardingCompleted';
  static const String isQuestionnaireCompleted = 'isQuestionnaireCompleted';
  static const String userName = 'userName';
  static const String userRole = 'userRole';
  static const String driverBaseLocation = 'driverBaseLocation';
  static const String vehicleBaseLocation = 'vehicleBaseLocation';
  static const String customerBaseLocation = 'customerBaseLocation';
  static const String userId = 'userId';
  static const String countryCode = 'countryCode';
  static const String mobileNumber = 'mobileNumber';
  static const String notificationPromptShown = 'notificationPromptShown';
  static const String selectedLanguage = 'selectedLanguage';
  static const String pushNotificationsEnabled = 'pushNotificationsEnabled';
  static const String deviceToken = 'deviceToken';
  static const String accessToken = 'accessToken';
  static const String refreshToken = 'refreshToken';
  static const String deviceId = 'deviceId';
  static const String isQrValidated = 'isQrValidated';
  static const String rememberMe = 'rememberMe';
  static const String rememberedEmail = 'rememberedEmail';
  static const String adminEmail = 'adminEmail';

  // Auth tokens are no longer stored in SharedPreferences. They live in
  // platform secure storage and are accessed through `TokenService` so they
  // are not readable from disk by other apps on rooted/jailbroken devices.
  @Deprecated('Use TokenService.getAccessToken() / saveTokens() instead.')
  static const String token = 'token';
}
