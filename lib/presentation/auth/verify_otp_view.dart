import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/auth/otp_input_field.dart';
import '../widgets/custom_widgets/custom_button.dart';
import 'verify_otp_view_model.dart';

class VerifyOtpView extends StatelessWidget {
  final String countryCode;
  final String mobileNumber;
  final UserRole selectedRole;

  const VerifyOtpView({
    super.key,
    required this.countryCode,
    required this.mobileNumber,
    this.selectedRole = UserRole.customer,
  });

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<VerifyOtpViewModel>(),
      onViewModelReady: (viewModel) {
        viewModel.init(
          countryCode: countryCode,
          mobileNumber: mobileNumber,
          selectedRole: selectedRole,
        );
      },
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.px24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Dimensions.px8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      Text(
                        StringConstants.verifyNumber,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px18,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimensions.px28),
                  Text(
                    StringConstants.verifyOtpTitle,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px28,
                      color: ColorConstants.dootxDarkText,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px8),
                  Text(
                    '${StringConstants.sentTo} ${viewModel.formattedNumber}',
                    style: AppTextStyles.regularText(
                      fontSize: Dimensions.px14,
                      color: ColorConstants.dootxTextGray,
                    ),
                  ),
                  const SizedBox(height: Dimensions.px36),
                  OtpInputField(
                    hasError: viewModel.hasOtpError,
                    onChanged: viewModel.onOtpChanged,
                  ),
                  const SizedBox(height: Dimensions.px20),
                  Center(
                    child: viewModel.canResend
                        ? GestureDetector(
                            onTap: viewModel.resendOtp,
                            child: Text(
                              StringConstants.resendOtp,
                              style: AppTextStyles.boldText(
                                fontSize: Dimensions.px14,
                                color: ColorConstants.dootxOrange,
                              ),
                            ),
                          )
                        : Text.rich(
                            TextSpan(
                              text: StringConstants.resendOtpIn,
                              style: AppTextStyles.regularText(
                                fontSize: Dimensions.px14,
                                color: ColorConstants.dootxTextGray,
                              ),
                              children: [
                                TextSpan(
                                  text: viewModel.resendTimerLabel,
                                  style: AppTextStyles.boldText(
                                    fontSize: Dimensions.px14,
                                    color: ColorConstants.dootxOrange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const Spacer(),
                  CustomButton(
                    label: StringConstants.verifyAndProceed,
                    state: viewModel.isBusy
                        ? ResponseState.loading
                        : ResponseState.empty,
                    btnColor: viewModel.isOtpComplete
                        ? ColorConstants.dootxOrange
                        : ColorConstants.dootxDisabledButton,
                    borderRadius: Dimensions.px12,
                    height: Dimensions.px52,
                    isEnabled: viewModel.isOtpComplete && !viewModel.isBusy,
                    style: AppTextStyles.boldText(
                      fontSize: Dimensions.px16,
                      color: ColorConstants.white,
                    ),
                    onTap: viewModel.verifyOtp,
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
