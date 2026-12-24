import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import 'onboarding_view_model.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  IconData _iconFor(String key) {
    switch (key) {
      case 'track':
        return Icons.my_location_rounded;
      case 'book':
        return Icons.local_shipping_rounded;
      default:
        return Icons.route_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<OnboardingViewModel>(),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: viewModel.skip,
                      child: Text(
                        StringConstants.skip,
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: viewModel.pages.length,
                      onPageChanged: viewModel.onPageChanged,
                      itemBuilder: (context, index) {
                        final page = viewModel.pages[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: Dimensions.px120,
                              height: Dimensions.px120,
                              decoration: BoxDecoration(
                                color: ColorConstants.dootxOrange.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _iconFor(page.iconKey),
                                size: Dimensions.px56,
                                color: ColorConstants.dootxOrange,
                              ),
                            ),
                            const SizedBox(height: Dimensions.px40),
                            Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.boldText(
                                fontSize: Dimensions.px28,
                                color: ColorConstants.dootxDarkText,
                              ),
                            ),
                            const SizedBox(height: Dimensions.px16),
                            Text(
                              page.description,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.regularText(
                                fontSize: Dimensions.px15,
                                color: ColorConstants.dootxTextGray,
                                height: 1.5,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(viewModel.pages.length, (index) {
                      final selected = index == viewModel.currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                          horizontal: Dimensions.px4,
                        ),
                        width: selected ? Dimensions.px24 : Dimensions.px8,
                        height: Dimensions.px8,
                        decoration: BoxDecoration(
                          color: selected
                              ? ColorConstants.dootxOrange
                              : ColorConstants.dootxProgressTrack,
                          borderRadius: BorderRadius.circular(Dimensions.px8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: Dimensions.px28),
                  CustomButton(
                    label: viewModel.isLastPage
                        ? StringConstants.getStarted
                        : StringConstants.next,
                    btnColor: ColorConstants.dootxOrange,
                    borderRadius: Dimensions.px12,
                    height: Dimensions.px52,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.white,
                    ),
                    onTap: () async {
                      if (viewModel.isLastPage) {
                        await viewModel.nextOrFinish();
                        return;
                      }
                      await _pageController.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
                  const SizedBox(height: Dimensions.px24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
