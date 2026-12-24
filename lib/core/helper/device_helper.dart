import 'dart:math';

import '../constants/device_type_constants.dart';
import '../constants/shared_prefs_constants.dart';
import '../helper/shared_pref_helper.dart';

class DeviceHelper {
  /// This application is running as a Web application.
  ///
  /// The Web app can be opened from:
  /// - Android Chrome
  /// - iPhone Safari
  /// - Desktop browser
  ///
  /// It should NOT use dart:io or Platform.isIOS/Platform.isAndroid.
  static String get deviceType {
    return DeviceType.android;
  }

  static Future<String> getDeviceToken() async {
    return await SharedPrefHelper.getString(
      SharedPrefs.deviceToken,
    ) ??
        '';
  }

  static Future<String> getOrCreateDeviceId() async {
    final existing = await SharedPrefHelper.getString(
      SharedPrefs.deviceId,
    );

    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final newId = _generateDeviceId();

    await SharedPrefHelper.setString(
      SharedPrefs.deviceId,
      newId,
    );

    return newId;
  }

  static String _generateDeviceId() {
    final random = Random.secure();

    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

    final timestamp =
    DateTime.now().millisecondsSinceEpoch.toRadixString(36);

    final buffer = StringBuffer();

    buffer.write('web');
    buffer.write('_');
    buffer.write(timestamp);
    buffer.write('_');

    for (int i = 0; i < 8; i++) {
      buffer.write(chars[random.nextInt(chars.length)]);
    }

    return buffer.toString();
  }
}