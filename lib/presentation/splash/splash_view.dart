import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/utils/base_view.dart';
import '../widgets/auth/daakbee_logo.dart';
import 'splash_view_model.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<SplashViewModel>(),
      onViewModelReady: (viewModel) => viewModel.initMethod(),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px32),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const DaakBeeLogo(
                    iconSize: Dimensions.px56,
                    fontSize: Dimensions.px32,
                    showNameBeside: true,
                    showNameBelow: true,
                  ),
                  const SizedBox(height: Dimensions.px12),
                  Text(
                    StringConstants.appTagline,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                  const Spacer(flex: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.px4),
                    child: LinearProgressIndicator(
                      value: viewModel.progress == 0
                          ? null
                          : viewModel.progress,
                      minHeight: Dimensions.px4,
                      backgroundColor: ColorConstants.dootxProgressTrack,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConstants.dootxOrange,
                      ),
                    ),
                  ),
                  const SizedBox(height: Dimensions.px12),
                  Text(
                    StringConstants.initializing,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px11,
                      color: ColorConstants.dootxMutedGray,
                      fontWeight: FontWeight.w500,
                    ).copyWith(letterSpacing: 2),
                  ),
                  const SizedBox(height: Dimensions.px40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
