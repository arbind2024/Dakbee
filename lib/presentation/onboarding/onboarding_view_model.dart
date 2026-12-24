import '../../core/constants/shared_prefs_constants.dart';
import '../../core/constants/string_constants.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/helper/shared_pref_helper.dart';
import '../../core/models/base_view_model.dart';
import '../auth/login_view.dart';

class OnboardingPageData {
  final String title;
  final String description;
  final String iconKey;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.iconKey,
  });
}

class OnboardingViewModel extends BaseViewModel {
  int currentPage = 0;

  final List<OnboardingPageData> pages = const [
    OnboardingPageData(
      title: StringConstants.onboardingTitle1,
      description: StringConstants.onboardingDesc1,
      iconKey: 'track',
    ),
    OnboardingPageData(
      title: StringConstants.onboardingTitle2,
      description: StringConstants.onboardingDesc2,
      iconKey: 'book',
    ),
    OnboardingPageData(
      title: StringConstants.onboardingTitle3,
      description: StringConstants.onboardingDesc3,
      iconKey: 'move',
    ),
  ];

  bool get isLastPage => currentPage == pages.length - 1;

  void onPageChanged(int index) {
    currentPage = index;
    notifyListeners();
  }

  Future<void> skip() => _completeAndGoLogin();

  Future<void> nextOrFinish() async {
    if (isLastPage) {
      await _completeAndGoLogin();
      return;
    }
    currentPage += 1;
    notifyListeners();
  }

  Future<void> _completeAndGoLogin() async {
    await SharedPrefHelper.setBool(SharedPrefs.isOnboardingCompleted, true);
    RoutingHelper.pushAndRemoveUntilToScreen(screen: const LoginView());
  }
}
