import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/location/location_input_field.dart';
import '../widgets/registration/dashed_upload_box.dart';
import '../widgets/registration/form_section_card.dart';
import '../widgets/registration/labeled_icon_field.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'driver_details_view_model.dart';

class DriverDetailsView extends StatelessWidget {
  final String userName;

  const DriverDetailsView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<DriverDetailsViewModel>(),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StringConstants.driverDetails,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px26,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        StringConstants.driverDetailsSubtitle,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.px16),
                        decoration: BoxDecoration(
                          color: ColorConstants.white,
                          borderRadius: BorderRadius.circular(Dimensions.px12),
                          border: Border.all(
                            color: ColorConstants.dootxBorderGray,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  StringConstants.profileCompletion,
                                  style: AppTextStyles.mediumText(
                                    fontSize: Dimensions.px13,
                                    color: ColorConstants.dootxDarkText,
                                  ),
                                ),
                                Text(
                                  '${(viewModel.completionPercent * 100).toInt()}%',
                                  style: AppTextStyles.boldText(
                                    fontSize: Dimensions.px13,
                                    color: ColorConstants.dootxOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Dimensions.px8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                Dimensions.px4,
                              ),
                              child: LinearProgressIndicator(
                                value: viewModel.completionPercent,
                                minHeight: Dimensions.px6,
                                backgroundColor:
                                    ColorConstants.dootxProgressTrack,
                                valueColor: const AlwaysStoppedAnimation(
                                  ColorConstants.dootxOrange,
                                ),
                              ),
                            ),
                            const SizedBox(height: Dimensions.px10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: Dimensions.px14,
                                  color: ColorConstants.dootxMutedGray,
                                ),
                                const SizedBox(width: Dimensions.px6),
                                Text(
                                  StringConstants.verificationStatusPending,
                                  style: AppTextStyles.regularText(
                                    fontSize: Dimensions.px12,
                                    color: ColorConstants.dootxTextGray,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.px14),
                      FormSectionCard(
                        title: StringConstants.personalInformation,
                        icon: Icons.person_outline,
                        children: [
                          LabeledIconField(
                            label:
                                '${StringConstants.fullName} ${StringConstants.asPerAadhar}',
                            hint: StringConstants.nameHintExample,
                            controller: viewModel.nameController,
                          ),
                          LabeledIconField(
                            label: StringConstants.dateOfBirth,
                            hint: StringConstants.dobHint,
                            readOnly: true,
                            controller: viewModel.dobController,
                            onTap: () => viewModel.pickDob(context),
                          ),
                          LabeledIconField(
                            label: StringConstants.aadhaarNumber,
                            hint: StringConstants.aadhaarHint,
                            controller: viewModel.aadhaarController,
                            keyboardType: TextInputType.number,
                            inputFormatters: aadhaarFormatters(),
                          ),
                          LocationInputField(
                            label: StringConstants.baseLocation,
                            hint: StringConstants.pickupLocationHint,
                            icon: Icons.radio_button_unchecked,
                            iconColor: ColorConstants.dootxOrange,
                            controller: viewModel.baseLocationController,
                            pickerTitle: StringConstants.selectBaseLocation,
                            requiredField: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px14),
                      FormSectionCard(
                        title: StringConstants.drivingLicense,
                        icon: Icons.badge_outlined,
                        children: [
                          LabeledIconField(
                            label: StringConstants.dlNumber,
                            hint: StringConstants.dlNumberHint,
                            controller: viewModel.dlController,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: DashedUploadBox(
                                  label: StringConstants.uploadDlFront,
                                  subtitle: StringConstants.uploadHintJpg,
                                  icon: Icons.cloud_upload_outlined,
                                  height: Dimensions.px140,
                                  isUploaded: viewModel.dlFrontUploaded,
                                  fileName: 'dl_front.jpg',
                                  onTap: viewModel.toggleDlFront,
                                ),
                              ),
                              const SizedBox(width: Dimensions.px12),
                              Expanded(
                                child: DashedUploadBox(
                                  label: StringConstants.uploadDlBack,
                                  subtitle: StringConstants.uploadHintJpg,
                                  icon: Icons.cloud_upload_outlined,
                                  height: Dimensions.px140,
                                  isUploaded: viewModel.dlBackUploaded,
                                  fileName: 'dl_back.jpg',
                                  onTap: viewModel.toggleDlBack,
                                ),
                              ),
                            ],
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
                  Dimensions.px24,
                ),
                child: CustomButton(
                  label: '${StringConstants.saveDetails} →',
                  state: viewModel.isBusy
                      ? ResponseState.loading
                      : ResponseState.empty,
                  btnColor: viewModel.canSave
                      ? ColorConstants.dootxOrange
                      : ColorConstants.dootxDisabledButton,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px52,
                  isEnabled: viewModel.canSave && !viewModel.isBusy,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px16,
                    color: ColorConstants.white,
                  ),
                  onTap: viewModel.saveDetails,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
