import '../constants/shared_prefs_constants.dart';
import 'shared_pref_helper.dart';

class AuthSessionHelper {
  static Future<void> saveAuthTokens({
    String? accessToken,
    String? refreshToken,
    String? userId,
    String? userName,
    String? countryCode,
    String? mobileNumber,
    required bool isProfileCompleted,
  }) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.accessToken, accessToken);
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.refreshToken, refreshToken);
    }
    if (userId != null && userId.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.userId, userId);
    }
    if (userName != null && userName.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.userName, userName);
    }
    if (countryCode != null && countryCode.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.countryCode, countryCode);
    }
    if (mobileNumber != null && mobileNumber.isNotEmpty) {
      await SharedPrefHelper.setString(SharedPrefs.mobileNumber, mobileNumber);
    }

    await SharedPrefHelper.setBool(
      SharedPrefs.isProfileCompleted,
      isProfileCompleted,
    );

    if (isProfileCompleted) {
      await markLoggedIn();
    } else {
      await SharedPrefHelper.setBool(SharedPrefs.isLoggedIn, false);
    }
  }

  static Future<void> markLoggedIn() async {
    await SharedPrefHelper.setBool(SharedPrefs.isLoggedIn, true);
    await SharedPrefHelper.setBool(SharedPrefs.isProfileCompleted, true);
  }

  static Future<void> markProfileCompleted() async {
    await SharedPrefHelper.setBool(SharedPrefs.isProfileCompleted, true);
    await SharedPrefHelper.setBool(SharedPrefs.isLoggedIn, true);
  }

  static Future<bool> isLoggedIn() async {
    final loggedIn = await SharedPrefHelper.getBool(SharedPrefs.isLoggedIn);
    final token = await SharedPrefHelper.getString(SharedPrefs.accessToken);
    return loggedIn && token != null && token.isNotEmpty;
  }

  static Future<bool> isProfileCompleted() {
    return SharedPrefHelper.getBool(SharedPrefs.isProfileCompleted);
  }

  static Future<bool> hasAccessToken() async {
    final token = await SharedPrefHelper.getString(SharedPrefs.accessToken);
    return token != null && token.isNotEmpty;
  }

  static Future<String> getCountryCode() async {
    return await SharedPrefHelper.getString(SharedPrefs.countryCode) ?? '+91';
  }

  static Future<String> getMobileNumber() async {
    return await SharedPrefHelper.getString(SharedPrefs.mobileNumber) ?? '';
  }

  static Future<void> saveRememberedEmail({
    required bool rememberMe,
    required String email,
  }) async {
    await SharedPrefHelper.setBool(SharedPrefs.rememberMe, rememberMe);
    if (rememberMe) {
      await SharedPrefHelper.setString(SharedPrefs.rememberedEmail, email);
    } else {
      await SharedPrefHelper.removeKey(SharedPrefs.rememberedEmail);
    }
  }

  static Future<bool> isRememberMeEnabled() {
    return SharedPrefHelper.getBool(SharedPrefs.rememberMe);
  }

  static Future<String> getRememberedEmail() async {
    return await SharedPrefHelper.getString(SharedPrefs.rememberedEmail) ?? '';
  }

  static Future<void> saveDriverBaseLocation(String location) {
    return SharedPrefHelper.setString(
      SharedPrefs.driverBaseLocation,
      location.trim(),
    );
  }

  static Future<void> saveVehicleBaseLocation(String location) {
    return SharedPrefHelper.setString(
      SharedPrefs.vehicleBaseLocation,
      location.trim(),
    );
  }

  static Future<void> saveCustomerBaseLocation(String location) {
    return SharedPrefHelper.setString(
      SharedPrefs.customerBaseLocation,
      location.trim(),
    );
  }

  static Future<String> getDriverBaseLocation() async {
    return await SharedPrefHelper.getString(SharedPrefs.driverBaseLocation) ??
        '';
  }

  static Future<String> getVehicleBaseLocation() async {
    return await SharedPrefHelper.getString(SharedPrefs.vehicleBaseLocation) ??
        '';
  }

  static Future<String> getCustomerBaseLocation() async {
    return await SharedPrefHelper.getString(SharedPrefs.customerBaseLocation) ??
        '';
  }

  static Future<String> getUserRole() async {
    return await SharedPrefHelper.getString(SharedPrefs.userRole) ?? 'customer';
  }

  static Future<String> getUserName() async {
    return await SharedPrefHelper.getString(SharedPrefs.userName) ?? '';
  }

  static Future<void> clearSession() async {
    await SharedPrefHelper.removeKey(SharedPrefs.isLoggedIn);
    await SharedPrefHelper.removeKey(SharedPrefs.isProfileCompleted);
    await SharedPrefHelper.removeKey(SharedPrefs.accessToken);
    await SharedPrefHelper.removeKey(SharedPrefs.refreshToken);
    await SharedPrefHelper.removeKey(SharedPrefs.userId);
    await SharedPrefHelper.removeKey(SharedPrefs.userName);
    await SharedPrefHelper.removeKey(SharedPrefs.countryCode);
    await SharedPrefHelper.removeKey(SharedPrefs.mobileNumber);
    await SharedPrefHelper.removeKey(SharedPrefs.userRole);
    await SharedPrefHelper.removeKey(SharedPrefs.driverBaseLocation);
    await SharedPrefHelper.removeKey(SharedPrefs.vehicleBaseLocation);
    await SharedPrefHelper.removeKey(SharedPrefs.customerBaseLocation);
  }
}
