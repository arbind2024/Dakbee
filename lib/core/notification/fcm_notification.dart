// import 'dart:async';
// import 'dart:io';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../di/injector.dart';
// import '../helper/app_logger.dart';
// import '../../presentation/alerts/alerts_view_model.dart';
// import 'local_notification.dart';
//
// Future<void> backgroundHandler(RemoteMessage message) async {
//   AppLogger.log(
//     'fcm_services/backgroundHandler: msg: ${message.notification!.title}',
//   );
// }
//
// class FcmNotificationService {
//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//
//   Future<void> initFCM() async {
//     await getToken();
//
//     LocalNotificationService.initialize();
//
//     _fcm.setForegroundNotificationPresentationOptions(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//
//     getInitialMessage();
//     onMessage();
//     onMessageOpenedApp();
//   }
//
//   /// this backgroundHandler works without tapping on the notification
//   void onBackgroundMessageHandler() {
//     FirebaseMessaging.onBackgroundMessage(backgroundHandler);
//   }
//
//   Future<void> getToken() async {
//     if (!Platform.isAndroid && !Platform.isIOS) return;
//
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     final token = await _fcm.getToken();
//     if (token != null) {
//       await prefs.setString('fcmToken', token);
//       AppLogger.log('device token:  $token');
//     }
//   }
//
//   void getInitialMessage() {
//     _fcm.getInitialMessage().then((message) {
//       if (message != null) {
//         AppLogger.log(
//           'fcm_services/getInitialMessage: msg: ${message.notification!.body}',
//         );
//       }
//     });
//   }
//
//   void onMessage() {
//     FirebaseMessaging.onMessage.listen((message) {
//       if (message.notification != null) {
//         LocalNotificationService.display(message);
//         AppLogger.log(
//           'fcm_services/onMessage: msg: ${message.notification!.title} ${message.notification!.body}',
//         );
//         try {
//           final alertsVm = injector<AlertsViewModel>();
//           alertsVm.onNewPushNotification();
//           unawaited(alertsVm.refreshUnreadCount());
//         } catch (_) {}
//       }
//     });
//   }
//
//   void onMessageOpenedApp() {
//     FirebaseMessaging.onMessageOpenedApp.listen((message) {
//       final routeFromMessage = message.data['route'];
//       AppLogger.log(routeFromMessage);
//     });
//   }
// }
