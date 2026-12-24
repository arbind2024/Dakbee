import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/dropdown_select_field.dart';
import '../widgets/registration/labeled_icon_field.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'fleet_setup_view_model.dart';

class FleetSetupView extends StatelessWidget {
  final String userName;
  final String mobileNumber;
  final String email;
  final UserRole role;

  const FleetSetupView({
    super.key,
    required this.userName,
    required this.mobileNumber,
    required this.email,
    this.role = UserRole.fleetOwner,
  });

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<FleetSetupViewModel>(),
      onViewModelReady: (vm) => vm.init(
        userName: userName,
        mobileNumber: mobileNumber,
        email: email,
        role: role,
      ),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
          appBar: const RegistrationAppBar(),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.px24,
                    Dimensions.px8,
                    Dimensions.px24,
                    Dimensions.px20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role == UserRole.driver
                            ? 'Driver account registration'
                            : 'Fleet account registration',
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px26,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        role == UserRole.driver
                            ? 'Enter your details to create your driver account.'
                            : 'Enter your personal, company, and business details to create your fleet account.',
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px24),
                      LabeledIconField(
                        label:
                            '${role == UserRole.driver ? StringConstants.fullName : StringConstants.ownerName} *',
                        hint: StringConstants.fullLegalName,
                        controller: viewModel.ownerNameController,
                        errorText: viewModel.fieldErrors['name'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Mobile Number *',
                        hint: '10-digit mobile number',
                        controller: viewModel.mobileController,
                        keyboardType: TextInputType.phone,
                        readOnly: mobileNumber.isNotEmpty,
                        errorText: viewModel.fieldErrors['mobile'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: '${StringConstants.emailAddress} *',
                        hint: 'name@example.com',
                        controller: viewModel.emailController,
                        keyboardType: TextInputType.emailAddress,
                        errorText: viewModel.fieldErrors['email'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      Text(
                        'Password *',
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      TextField(
                        controller: viewModel.passwordController,
                        obscureText: !viewModel.isPasswordVisible,
                        decoration: InputDecoration(
                          hintText: 'At least 6 characters',
                          errorText: viewModel.fieldErrors['password'],
                          filled: true,
                          fillColor: ColorConstants.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              Dimensions.px10,
                            ),
                            borderSide: const BorderSide(
                              color: ColorConstants.dootxBorderGray,
                            ),
                          ),
                          suffixIcon: IconButton(
                            onPressed: viewModel.togglePasswordVisibility,
                            icon: Icon(
                              viewModel.isPasswordVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (role != UserRole.driver) ...[
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: 'Trade Name *',
                          hint: 'e.g. Apex Retailers',
                          controller: viewModel.tradeNameController,
                          errorText: viewModel.fieldErrors['tradeName'],
                        ),
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: '${StringConstants.businessCompanyName} *',
                          hint: StringConstants.registeredBusinessName,
                          controller: viewModel.companyController,
                          errorText: viewModel.fieldErrors['companyName'],
                        ),
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: '${StringConstants.gstNumber} *',
                          hint: StringConstants.gstHint,
                          controller: viewModel.gstController,
                          errorText: viewModel.fieldErrors['gstNumber'],
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[A-Za-z0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(15),
                          ],
                        ),
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: '${StringConstants.panNumber} *',
                          hint: StringConstants.panHint,
                          controller: viewModel.panController,
                          errorText: viewModel.fieldErrors['panNumber'],
                          inputFormatters: panFormatters(),
                          suffix: const Icon(
                            Icons.badge_outlined,
                            color: ColorConstants.dootxMutedGray,
                            size: Dimensions.px20,
                          ),
                        ),
                      ],
                      const SizedBox(height: Dimensions.px20),
                      Text(
                        role == UserRole.driver
                            ? 'Address'
                            : StringConstants.businessAddress,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px12),
                      LabeledIconField(
                        label: '${StringConstants.addressLine1} *',
                        hint: StringConstants.addressHint,
                        controller: viewModel.addressLine1Controller,
                        errorText: viewModel.fieldErrors['addressLine1'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Address Line 2',
                        hint: 'Apartment, sector, landmark (optional)',
                        controller: viewModel.addressLine2Controller,
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: '${StringConstants.city} *',
                        hint: 'e.g. Noida',
                        controller: viewModel.cityController,
                        errorText: viewModel.fieldErrors['city'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      DropdownSelectField(
                        label: '${StringConstants.state} *',
                        value: viewModel.state,
                        placeholder: StringConstants.selectState,
                        options: viewModel.states,
                        onSelected: viewModel.onStateSelected,
                        errorText: viewModel.fieldErrors['state'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: '${StringConstants.pinCode} *',
                        hint: '000000',
                        controller: viewModel.pinController,
                        errorText: viewModel.fieldErrors['pincode'],
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'License Number *',
                        hint: 'Enter your license number',
                        controller: viewModel.licenseController,
                        errorText: viewModel.fieldErrors['licenseNumber'],
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Remarks',
                        hint: 'Optional',
                        controller: viewModel.remarksController,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.px24,
                  Dimensions.px8,
                  Dimensions.px24,
                  Dimensions.px24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (viewModel.apiError != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: Dimensions.px12),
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
                    CustomButton(
                      label: role == UserRole.driver
                          ? 'Register Driver'
                          : 'Register Fleet',
                      state: viewModel.isBusy
                          ? ResponseState.loading
                          : ResponseState.empty,
                      btnColor: ColorConstants.dootxOrange,
                      borderRadius: Dimensions.px12,
                      height: Dimensions.px52,
                      isEnabled: !viewModel.isBusy,
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px16,
                        color: ColorConstants.white,
                      ),
                      onTap: viewModel.registerAccount,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
