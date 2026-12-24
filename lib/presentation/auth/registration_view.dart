import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/enums/user_role_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/dropdown_select_field.dart';
import '../widgets/registration/labeled_icon_field.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'registration_view_model.dart';

class RegistrationView extends StatelessWidget {
  final String countryCode;
  final String mobileNumber;
  final UserRole selectedRole;

  const RegistrationView({
    super.key,
    required this.countryCode,
    required this.mobileNumber,
    this.selectedRole = UserRole.customer,
  });

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<RegistrationViewModel>(),
      onViewModelReady: (viewModel) {
        viewModel.init(
          countryCode: countryCode,
          mobileNumber: mobileNumber,
          selectedRole: selectedRole,
        );
      },
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: const RegistrationAppBar(),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.px24,
                    Dimensions.px8,
                    Dimensions.px24,
                    Dimensions.px24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StringConstants.tellUsAboutYourselfTitle,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px26,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        viewModel.selectedRole == UserRole.driver
                            ? StringConstants.tellUsAboutYourselfDriver
                            : viewModel.selectedRole == UserRole.fleetOwner
                            ? StringConstants.tellUsAboutYourselfFleetOwner
                            : StringConstants.tellUsAboutYourselfCustomer,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px28),
                      if (viewModel.selectedRole != UserRole.driver) ...[
                        Center(
                          child: GestureDetector(
                            onTap: viewModel.pickPhoto,
                            child: CustomPaint(
                              painter: _CircleDashPainter(),
                              child: Container(
                                width: Dimensions.px100,
                                height: Dimensions.px100,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFEEF3F8),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: viewModel.photoPath != null
                                    ? Image.file(
                                        File(viewModel.photoPath!),
                                        fit: BoxFit.cover,
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.photo_camera_outlined,
                                            color:
                                                ColorConstants.dootxMutedGray,
                                            size: Dimensions.px28,
                                          ),
                                          const SizedBox(
                                            height: Dimensions.px4,
                                          ),
                                          Text(
                                            StringConstants.upload,
                                            style: AppTextStyles.mediumText(
                                              fontSize: Dimensions.px12,
                                              color:
                                                  ColorConstants.dootxTextGray,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: Dimensions.px28),
                      ],
                      LabeledIconField(
                        label: StringConstants.fullNameRequired,
                        hint: StringConstants.nameHintExample,
                        prefixIcon: Icons.person_outline,
                        controller: viewModel.nameController,
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: viewModel.selectedRole == UserRole.driver
                            ? '${StringConstants.emailAddress} *'
                            : StringConstants.emailOptional,
                        hint: StringConstants.enterEmailAddress,
                        prefixIcon: Icons.mail_outline,
                        controller: viewModel.emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      if (viewModel.selectedRole != UserRole.driver) ...[
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: StringConstants.dateOfBirth,
                          hint: StringConstants.dobHint,
                          prefixIcon: Icons.calendar_today_outlined,
                          readOnly: true,
                          controller: viewModel.dobController,
                          onTap: () => viewModel.pickDateOfBirth(context),
                        ),
                        const SizedBox(height: Dimensions.px16),
                        DropdownSelectField(
                          label: StringConstants.gender,
                          value: viewModel.gender,
                          placeholder: StringConstants.selectGender,
                          prefixIcon: Icons.wc_outlined,
                          options: viewModel.genders,
                          onSelected: viewModel.onGenderSelected,
                        ),
                        const SizedBox(height: Dimensions.px16),
                        DropdownSelectField(
                          label: StringConstants.preferredLanguage,
                          value: viewModel.preferredLanguage,
                          placeholder: 'English',
                          prefixIcon: Icons.public,
                          options: viewModel.languages,
                          onSelected: viewModel.onLanguageSelected,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.px24,
                  Dimensions.px8,
                  Dimensions.px24,
                  Dimensions.px20,
                ),
                child: Column(
                  children: [
                    CustomButton(
                      label: '${StringConstants.continueString} →',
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
                    if (viewModel.selectedRole == UserRole.customer)
                      TextButton(
                        onPressed: viewModel.skipForNow,
                        child: Text(
                          StringConstants.skipForNow,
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

class _CircleDashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ColorConstants.dootxBorderGray
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dash = 5.0;
    const gap = 4.0;
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final circumference = 2 * 3.14159 * radius;
    var drawn = 0.0;
    while (drawn < circumference) {
      final start = drawn / radius;
      final end = (drawn + dash) / radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start - 1.5708,
        end - start,
        false,
        paint,
      );
      drawn += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
