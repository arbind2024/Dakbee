// import 'dart:io';
//
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/scheduler.dart';
//
// import '../constants/app_constants.dart';
// import '../helper/app_logger.dart';
// import 'fcm_notification.dart';
// import 'notification_permission_helper.dart';
//
// /// Shows the notification value prompt on Home after login when permission is off.
// class NotificationPromptService {
//   static bool _promptInFlight = false;
//
//   static void resetSession() {
//     _promptInFlight = false;
//   }
//
//   static void schedulePromptAfterNavigation() {
//     SchedulerBinding.instance.addPostFrameCallback((_) {
//       Future<void>.delayed(const Duration(milliseconds: 800), promptIfNeeded);
//     });
//   }
//
//   static Future<void> promptIfNeeded() async {
//     if (_promptInFlight) return;
//     if (!Platform.isAndroid && !Platform.isIOS) return;
//
//     _promptInFlight = true;
//     try {
//       final enabled = await NotificationPermissionHelper.areNotificationsEnabled();
//       AppLogger.log('Notification permission enabled: $enabled');
//
//       if (enabled) {
//         await FcmNotificationService().getToken();
//         return;
//       }
//
//       BuildContext? dialogContext;
//       for (var attempt = 0; attempt < 10; attempt++) {
//         await Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
//         final context = AppConstants.globalNavKey.currentContext;
//         if (context != null && context.mounted) {
//           dialogContext = context;
//           break;
//         }
//       }
//
//       if (dialogContext == null || !dialogContext.mounted) {
//         AppLogger.log('Notification prompt skipped: no navigator context');
//         _promptInFlight = false;
//         return;
//       }
//
//       final shouldEnable = await showDialog<bool>(
//         context: dialogContext,
//         barrierDismissible: false,
//         builder: (ctx) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: Text('notificationPermissionTitle'.tr()),
//           content: Text(
//             'notificationPermissionMessage'.tr(),
//             style: const TextStyle(height: 1.4),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(ctx, false),
//               child: Text('notificationPermissionNotNow'.tr()),
//             ),
//             TextButton(
//               onPressed: () => Navigator.pop(ctx, true),
//               child: Text('notificationPermissionEnable'.tr()),
//             ),
//           ],
//         ),
//       );
//
//       if (shouldEnable == true) {
//         final granted =
//             await NotificationPermissionHelper.requestPermission();
//         AppLogger.log('Notification permission granted: $granted');
//       }
//
//       await FcmNotificationService().getToken();
//     } finally {
//       _promptInFlight = false;
//     }
//   }
// }
