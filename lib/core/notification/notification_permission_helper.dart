// import 'dart:io';
//
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// import 'local_notification.dart';
//
// class NotificationPermissionHelper {
//   static Future<bool> areNotificationsEnabled() async {
//     if (Platform.isIOS) {
//       final settings =
//           await FirebaseMessaging.instance.getNotificationSettings();
//       return settings.authorizationStatus == AuthorizationStatus.authorized ||
//           settings.authorizationStatus == AuthorizationStatus.provisional;
//     }
//
//     if (Platform.isAndroid) {
//       final status = await Permission.notification.status;
//       if (status.isDenied ||
//           status.isPermanentlyDenied ||
//           status.isRestricted) {
//         return false;
//       }
//
//       final systemEnabled =
//           await LocalNotificationService.androidImplementation
//               ?.areNotificationsEnabled();
//       return systemEnabled ?? status.isGranted;
//     }
//
//     return false;
//   }
//
//   static Future<bool> requestPermission() async {
//     if (Platform.isIOS) {
//       final settings = await FirebaseMessaging.instance.requestPermission(
//         alert: true,
//         badge: true,
//         sound: true,
//       );
//       return settings.authorizationStatus == AuthorizationStatus.authorized ||
//           settings.authorizationStatus == AuthorizationStatus.provisional;
//     }
//
//     if (Platform.isAndroid) {
//       var status = await Permission.notification.status;
//       if (!status.isGranted) {
//         status = await Permission.notification.request();
//       }
//       if (status.isGranted) return true;
//
//       final pluginGranted = await LocalNotificationService.androidImplementation
//           ?.requestNotificationsPermission();
//       return pluginGranted ?? status.isGranted;
//     }
//
//     return false;
//   }
// }
