import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/auth/daakbee_logo.dart';
import '../widgets/custom_widgets/custom_button.dart';
import 'welcome_view_model.dart';

class WelcomeView extends StatelessWidget {
  final String userName;

  const WelcomeView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<WelcomeViewModel>(),
      onViewModelReady: (viewModel) => viewModel.init(userName: userName),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px24),
              child: Column(
                children: [
                  const SizedBox(height: Dimensions.px8),
                  Row(
                    children: [
                      const DaakBeeLogo(
                        iconSize: Dimensions.px36,
                        fontSize: Dimensions.px18,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      CircleAvatar(
                        radius: Dimensions.px16,
                        backgroundColor: ColorConstants.dootxFieldBg,
                        child: Text(
                          viewModel.userName.isNotEmpty
                              ? viewModel.userName[0].toUpperCase()
                              : 'U',
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px14,
                            color: ColorConstants.dootxDarkText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: Dimensions.px90,
                    height: Dimensions.px90,
                    decoration: const BoxDecoration(
                      color: ColorConstants.dootxSuccess,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: ColorConstants.white,
                      size: Dimensions.px48,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px28),
                  Text.rich(
                    TextSpan(
                      text: 'Welcome to ',
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px26,
                        color: ColorConstants.dootxDarkText,
                      ),
                      children: [
                        TextSpan(
                          text: StringConstants.appTitle,
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px26,
                            color: ColorConstants.dootxOrange,
                          ),
                        ),
                        TextSpan(
                          text: ', ${viewModel.userName}!',
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px26,
                            color: ColorConstants.dootxOrange,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimensions.px12),
                  Text(
                    viewModel.role == UserRole.driver
                        ? StringConstants.accountReadyDriver
                        : viewModel.role == UserRole.fleetOwner
                            ? StringConstants.accountReadyFleetOwner
                            : StringConstants.accountReadyCustomer,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: ColorConstants.dootxTextGray,
                      height: 1.45,
                    ),
                  ),
                  if (viewModel.baseLocation.isNotEmpty) ...[
                    const SizedBox(height: Dimensions.px16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: Dimensions.px16,
                          color: ColorConstants.dootxOrange,
                        ),
                        const SizedBox(width: Dimensions.px6),
                        Flexible(
                          child: Text(
                            viewModel.baseLocation,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.mediumText(
                              fontSize: Dimensions.px13,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: Dimensions.px32),
                  CustomButton(
                    label: '${StringConstants.goToDashboard} →',
                    btnColor: ColorConstants.dootxOrange,
                    borderRadius: Dimensions.px12,
                    height: Dimensions.px52,
                    width: Dimensions.px220,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px15,
                      color: ColorConstants.white,
                    ),
                    onTap: viewModel.goToDashboard,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        StringConstants.setupComplete,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      Text(
                        '100%',
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxSuccess,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimensions.px8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.px4),
                    child: const LinearProgressIndicator(
                      value: 1,
                      minHeight: Dimensions.px6,
                      backgroundColor: ColorConstants.dootxProgressTrack,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ColorConstants.dootxSuccess,
                      ),
                    ),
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
