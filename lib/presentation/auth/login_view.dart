import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/utils/base_view.dart';
import '../widgets/auth/daakbee_logo.dart';
import '../widgets/auth/user_role_toggle.dart';
import '../widgets/custom_widgets/custom_button.dart';
import 'customer_registration_view.dart';
import 'fleet_setup_view.dart';
import 'login_view_model.dart';
import 'registration_view.dart';

class LoginView extends StatelessWidget {
  final UserRole initialRole;

  const LoginView({super.key, this.initialRole = UserRole.customer});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<LoginViewModel>(),
      onViewModelReady: (viewModel) => viewModel.init(initialRole: initialRole),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: Dimensions.px40),
                  const Center(
                    child: DaakBeeLogo(
                      iconSize: Dimensions.px48,
                      fontSize: Dimensions.px22,
                      showNameBeside: false,
                      showNameBelow: true,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px8),
                  Text(
                    viewModel.selectedRole == UserRole.driver
                        ? StringConstants.welcomeBackDriver
                        : viewModel.selectedRole == UserRole.fleetOwner
                        ? StringConstants.welcomeBackFleetOwner
                        : StringConstants.welcomeBackCustomer,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px32),
                  UserRoleToggle(
                    selectedRole: viewModel.selectedRole,
                    onChanged: viewModel.onRoleChanged,
                  ),
                  const SizedBox(height: Dimensions.px28),
                  Text(
                    StringConstants.mobileNumberLabel,
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px12,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px8),
                  Container(
                    height: Dimensions.px52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.px12),
                      border: Border.all(color: ColorConstants.dootxBorderGray),
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.px12,
                          ),
                          child: Row(
                            children: [
                              const Text(
                                '🇮🇳',
                                style: TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: Dimensions.px6),
                              Text(
                                '+91',
                                style: AppTextStyles.mediumText(
                                  fontSize: Dimensions.px14,
                                  color: ColorConstants.dootxDarkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: Dimensions.px28,
                          color: ColorConstants.dootxBorderGray,
                        ),
                        Expanded(
                          child: TextField(
                            controller: viewModel.identifierController,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            autocorrect: false,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px14,
                              color: ColorConstants.dootxDarkText,
                            ),
                            decoration: InputDecoration(
                              hintText: StringConstants.enterTenDigitNumber,
                              hintStyle: AppTextStyles.regularText(
                                fontSize: Dimensions.px14,
                                color: ColorConstants.dootxMutedGray,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.px12,
                                vertical: Dimensions.px14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (viewModel.usesPasswordLogin) ...[
                    const SizedBox(height: Dimensions.px20),
                    Text(
                      StringConstants.password,
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px12,
                        color: ColorConstants.dootxTextGray,
                      ),
                    ),
                    const SizedBox(height: Dimensions.px8),
                    Container(
                      height: Dimensions.px52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Dimensions.px12),
                        border: Border.all(
                          color: ColorConstants.dootxBorderGray,
                        ),
                      ),
                      child: TextField(
                        controller: viewModel.passwordController,
                        obscureText: !viewModel.isPasswordVisible,
                        autofillHints: const [AutofillHints.password],
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxDarkText,
                        ),
                        decoration: InputDecoration(
                          hintText: StringConstants.password,
                          hintStyle: AppTextStyles.regularText(
                            fontSize: Dimensions.px14,
                            color: ColorConstants.dootxMutedGray,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.px12,
                            vertical: Dimensions.px14,
                          ),
                          suffixIcon: IconButton(
                            onPressed: viewModel.togglePasswordVisibility,
                            icon: Icon(
                              viewModel.isPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: ColorConstants.dootxMutedGray,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (viewModel.apiError != null) ...[
                    const SizedBox(height: Dimensions.px12),
                    Container(
                      padding: const EdgeInsets.all(Dimensions.px12),
                      decoration: BoxDecoration(
                        color: ColorConstants.dootxDangerSoft,
                        borderRadius: BorderRadius.circular(Dimensions.px8),
                      ),
                      child: Text(
                        viewModel.apiError!,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.milanoRed,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Dimensions.px28),
                  CustomButton(
                    label: viewModel.usesPasswordLogin
                        ? StringConstants.login
                        : StringConstants.continueString,
                    state: viewModel.isBusy
                        ? ResponseState.loading
                        : ResponseState.empty,
                    btnColor: viewModel.isValid && !viewModel.isBusy
                        ? ColorConstants.dootxOrange
                        : ColorConstants.dootxDisabledButton,
                    borderRadius: Dimensions.px12,
                    height: Dimensions.px52,
                    isEnabled: !viewModel.isBusy,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.white,
                    ),
                    onTap: viewModel.login,
                  ),
                  if (viewModel.selectedRole == UserRole.customer ||
                      viewModel.selectedRole == UserRole.driver) ...[
                    const SizedBox(height: Dimensions.px12),
                    TextButton(
                      onPressed: () {
                        if (viewModel.selectedRole == UserRole.customer) {
                          RoutingHelper.pushToScreen(
                            screen: const CustomerRegistrationView(
                              userName: 'User',
                              mobileNumber: '',
                              email: '',
                            ),
                          );
                          return;
                        }
                        RoutingHelper.pushToScreen(
                          screen: const RegistrationView(
                            countryCode: '+91',
                            mobileNumber: '',
                            selectedRole: UserRole.driver,
                          ),
                        );
                      },
                      child: Text(
                        viewModel.selectedRole == UserRole.customer
                            ? 'New customer? Register here'
                            : 'New driver? Register here',
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxOrange,
                        ),
                      ),
                    ),
                  ],
                  if (viewModel.selectedRole == UserRole.fleetOwner) ...[
                    const SizedBox(height: Dimensions.px12),
                    TextButton(
                      onPressed: () {
                        RoutingHelper.pushToScreen(
                          screen: const FleetSetupView(
                            userName: 'User',
                            mobileNumber: '',
                            email: '',
                          ),
                        );
                      },
                      child: Text(
                        'New fleet owner? Register here',
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxOrange,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: Dimensions.px40),
                  Text.rich(
                    TextSpan(
                      text: StringConstants.byContinuingAgree,
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px12,
                        color: ColorConstants.dootxTextGray,
                      ),
                      children: [
                        TextSpan(
                          text: StringConstants.termsOfService,
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px12,
                            color: ColorConstants.dootxDarkText,
                            isUnderline: true,
                          ),
                        ),
                        TextSpan(
                          text: StringConstants.and,
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px12,
                            color: ColorConstants.dootxTextGray,
                          ),
                        ),
                        TextSpan(
                          text: StringConstants.privacyPolicyLabel,
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px12,
                            color: ColorConstants.dootxDarkText,
                            isUnderline: true,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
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
