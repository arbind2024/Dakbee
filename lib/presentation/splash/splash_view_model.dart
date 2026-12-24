import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/constants/shared_prefs_constants.dart';
import '../../core/models/base_view_model.dart';
import '../auth/login_view.dart';
import '../auth/registration_view.dart';
import '../onboarding/onboarding_view.dart';
import '../shell/app_shell_view.dart';

class SplashViewModel extends BaseViewModel {
  double progress = 0;

  Future<void> initMethod() async {
    for (var i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      progress = i / 10;
      notifyListeners();
    }
    await _routeNext();
  }

  Future<void> _routeNext() async {
    final loggedIn = await AuthSessionHelper.isLoggedIn();
    final profileCompleted = await AuthSessionHelper.isProfileCompleted();
    final onboardingDone = await SharedPrefHelper.getBool(
      SharedPrefs.isOnboardingCompleted,
    );

    if (loggedIn && profileCompleted) {
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: const AppShellView(),
      );
      return;
    }

    if (await AuthSessionHelper.hasAccessToken() && !profileCompleted) {
      final countryCode = await AuthSessionHelper.getCountryCode();
      final mobileNumber = await AuthSessionHelper.getMobileNumber();
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: RegistrationView(
          countryCode: countryCode,
          mobileNumber: mobileNumber,
        ),
      );
      return;
    }

    if (!onboardingDone) {
      RoutingHelper.pushAndRemoveUntilToScreen(
        screen: const OnboardingView(),
      );
      return;
    }

    RoutingHelper.pushAndRemoveUntilToScreen(screen: const LoginView());
  }
}
