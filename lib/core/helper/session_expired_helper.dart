import 'auth_session_helper.dart';

/// Handles forced logout when refresh-token fails (401).
/// Wire [onForceLogout] from `main.dart` after DI init so DioClient
/// does not depend on presentation / injector.
class SessionExpiredHelper {
  static Future<void> Function()? onForceLogout;

  static Future<void> handle() async {
    final callback = onForceLogout;
    if (callback != null) {
      await callback();
      return;
    }

    await AuthSessionHelper.clearSession();
  }
}
