import 'package:permission_handler/permission_handler.dart';

class NotificationPermissionHelper {
  static Future<bool> areNotificationsEnabled() async {
    final status = await Permission.notification.status;
    return status.isGranted || status.isLimited || status.isProvisional;
  }

  static Future<bool> requestPermission() async {
    var status = await Permission.notification.status;

    if (status.isGranted || status.isLimited || status.isProvisional) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      status = await Permission.notification.status;
      return status.isGranted || status.isLimited || status.isProvisional;
    }

    status = await Permission.notification.request();

    if (status.isGranted || status.isLimited || status.isProvisional) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      status = await Permission.notification.status;
      return status.isGranted || status.isLimited || status.isProvisional;
    }

    return false;
  }
}
