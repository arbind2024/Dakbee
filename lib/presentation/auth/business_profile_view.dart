import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/dropdown_select_field.dart';
import '../widgets/registration/form_section_card.dart';
import '../widgets/registration/labeled_icon_field.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'business_profile_view_model.dart';

class BusinessProfileView extends StatelessWidget {
  final String userName;

  const BusinessProfileView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<BusinessProfileViewModel>(),
      onViewModelReady: (vm) => vm.init(userName: userName),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: const RegistrationAppBar(),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.px20,
                    Dimensions.px8,
                    Dimensions.px20,
                    Dimensions.px20,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: Dimensions.px64,
                        height: Dimensions.px64,
                        decoration: const BoxDecoration(
                          color: ColorConstants.dootxFieldBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          size: Dimensions.px30,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      Text(
                        StringConstants.setupBusinessProfile,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px24,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        StringConstants.setupBusinessSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px13,
                          color: ColorConstants.dootxTextGray,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px24),
                      FormSectionCard(
                        title: StringConstants.basicDetails,
                        icon: Icons.business_center_outlined,
                        children: [
                          LabeledIconField(
                            label: StringConstants.businessCompanyName,
                            hint: StringConstants.businessNameHint,
                            controller: viewModel.businessNameController,
                          ),
                          DropdownSelectField(
                            label: StringConstants.businessType,
                            value: viewModel.businessType,
                            placeholder: StringConstants.selectBusinessType,
                            options: viewModel.businessTypes,
                            onSelected: viewModel.onBusinessTypeSelected,
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px14),
                      FormSectionCard(
                        title: StringConstants.taxInformation,
                        icon: Icons.receipt_long_outlined,
                        children: [
                          LabeledIconField(
                            label: StringConstants.gstNumber,
                            hint: StringConstants.gstHint,
                            controller: viewModel.gstController,
                            keyboardType: TextInputType.text,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(15),
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[A-Za-z0-9]'),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              SizedBox(
                                width: Dimensions.px24,
                                height: Dimensions.px24,
                                child: Checkbox(
                                  value: viewModel.noGst,
                                  activeColor: ColorConstants.dootxOrange,
                                  onChanged: viewModel.toggleNoGst,
                                ),
                              ),
                              const SizedBox(width: Dimensions.px8),
                              Expanded(
                                child: Text(
                                  StringConstants.noGstAddLater,
                                  style: AppTextStyles.regularText(
                                    fontSize: Dimensions.px13,
                                    color: ColorConstants.dootxDarkText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px14),
                      FormSectionCard(
                        title: StringConstants.businessAddress,
                        icon: Icons.location_on_outlined,
                        children: [
                          LabeledIconField(
                            label: StringConstants.addressLine1,
                            hint: StringConstants.addressHint,
                            controller: viewModel.addressController,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child:                           LabeledIconField(
                            label: '${StringConstants.city} *',
                            hint: 'e.g. Mumbai',
                            prefixIcon: Icons.location_city_outlined,
                            controller: viewModel.cityController,
                          ),
                              ),
                              const SizedBox(width: Dimensions.px12),
                              Expanded(
                                child: LabeledIconField(
                                  label: StringConstants.pinCode,
                                  hint: StringConstants.pinHint,
                                  controller: viewModel.pinController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: pinFormatters(),
                                ),
                              ),
                            ],
                          ),
                          DropdownSelectField(
                            label: '${StringConstants.state} *',
                            value: viewModel.state,
                            placeholder: StringConstants.selectState,
                            options: viewModel.states,
                            onSelected: viewModel.onStateSelected,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.px20,
                  Dimensions.px8,
                  Dimensions.px20,
                  Dimensions.px20,
                ),
                child: Column(
                  children: [
                    CustomButton(
                      label: StringConstants.continueString,
                      state: viewModel.isBusy
                          ? ResponseState.loading
                          : ResponseState.empty,
                      btnColor: viewModel.canContinue
                          ? ColorConstants.dootxOrange
                          : ColorConstants.dootxDisabledButton,
                      borderRadius: Dimensions.px12,
                      height: Dimensions.px52,
                      isEnabled: viewModel.canContinue && !viewModel.isBusy,
                      style: AppTextStyles.boldText(
                        fontSize: Dimensions.px16,
                        color: ColorConstants.white,
                      ),
                      onTap: viewModel.continueNext,
                    ),
                    TextButton(
                      onPressed: viewModel.skip,
                      child: Text(
                        StringConstants.skipBusinessDetails,
                        style: AppTextStyles.mediumText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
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
