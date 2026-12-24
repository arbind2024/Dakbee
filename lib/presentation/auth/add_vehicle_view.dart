import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/location/location_input_field.dart';
import '../widgets/registration/choice_chip_group.dart';
import '../widgets/registration/dashed_upload_box.dart';
import '../widgets/registration/labeled_icon_field.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'add_vehicle_view_model.dart';
import '../../core/models/fleet_booking_models.dart';
import '../../core/utils/upper_case_text_formatter.dart';

class AddVehicleView extends StatelessWidget {
  final String userName;
  final bool returnToCaller;
  final bool ownedByDriver;
  final FleetVehicle? editing;

  const AddVehicleView({
    super.key,
    required this.userName,
    this.returnToCaller = false,
    this.ownedByDriver = false,
    this.editing,
  });

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<AddVehicleViewModel>(),
      onViewModelReady: (vm) => vm.init(
        userName: userName,
        returnToCaller: returnToCaller,
        ownedByDriver: ownedByDriver,
        editing: editing,
      ),
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.alabaster,
          appBar: const RegistrationAppBar(
            showNotification: true,
            showHelp: false,
          ),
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
                        StringConstants.addYourVehicle,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px26,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        StringConstants.addVehicleSubtitle,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px20),
                      Text(
                        StringConstants.vehicleDetails,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const Divider(height: Dimensions.px24),
                      LabeledIconField(
                        label: StringConstants.vehicleNumber,
                        hint: StringConstants.vehicleNumberHint,
                        controller: viewModel.vehicleNumberController,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z0-9 ]'),
                          ),
                          UpperCaseTextFormatter(),
                        ],
                      ),
                      if (viewModel.editing == null) ...[
                        const SizedBox(height: Dimensions.px16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(Dimensions.px14),
                          decoration: BoxDecoration(
                            color: ColorConstants.white,
                            borderRadius: BorderRadius.circular(
                              Dimensions.px10,
                            ),
                            border: Border.all(
                              color: ColorConstants.dootxBorderGray,
                            ),
                          ),
                          child: Text(
                            'Category: ${viewModel.vehicleType}',
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px14,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: Dimensions.px16),
                      Text(
                        StringConstants.vehicleType,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      DropdownButtonFormField<String>(
                        key: ValueKey(viewModel.vehicleType),
                        initialValue: viewModel.vehicleType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: ColorConstants.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.px14,
                            vertical: Dimensions.px14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              Dimensions.px10,
                            ),
                            borderSide: const BorderSide(
                              color: ColorConstants.dootxBorderGray,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              Dimensions.px10,
                            ),
                            borderSide: const BorderSide(
                              color: ColorConstants.dootxBorderGray,
                            ),
                          ),
                        ),
                        hint: Text(
                          viewModel.isLoadingVehicleTypes
                              ? 'Loading vehicle types...'
                              : 'Select vehicle type',
                        ),
                        items: viewModel.vehicleTypes
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option.value,
                                child: Text(
                                  option.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged:
                            viewModel.isLoadingVehicleTypes ||
                                viewModel.vehicleTypes.isEmpty
                            ? null
                            : (value) {
                                if (value != null) {
                                  viewModel.onVehicleTypeSelected(value);
                                }
                              },
                      ),
                      if (viewModel.vehicleTypesError != null) ...[
                        const SizedBox(height: Dimensions.px8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                viewModel.vehicleTypesError!,
                                style: AppTextStyles.regularText(
                                  fontSize: Dimensions.px12,
                                  color: ColorConstants.milanoRed,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: viewModel.isLoadingVehicleTypes
                                  ? null
                                  : viewModel.loadVehicleTypes,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: Dimensions.px16),
                      Text(
                        StringConstants.bodyType,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      ChoiceChipGroup(
                        options: viewModel.bodyTypes,
                        selected: viewModel.bodyType,
                        onSelected: viewModel.onBodyTypeSelected,
                        darkSelected: true,
                      ),
                      const SizedBox(height: Dimensions.px16),
                      Text(
                        viewModel.editing == null
                            ? '${StringConstants.loadCapacity} *'
                            : StringConstants.loadCapacity,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px12,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Container(
                        height: Dimensions.px52,
                        decoration: BoxDecoration(
                          color: ColorConstants.white,
                          borderRadius: BorderRadius.circular(Dimensions.px10),
                          border: Border.all(
                            color: ColorConstants.dootxBorderGray,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: viewModel.capacityController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: AppTextStyles.regularText(
                                  fontSize: Dimensions.px14,
                                  color: ColorConstants.dootxDarkText,
                                ),
                                decoration: InputDecoration(
                                  hintText: '0.0',
                                  hintStyle: AppTextStyles.regularText(
                                    fontSize: Dimensions.px14,
                                    color: ColorConstants.dootxMutedGray,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.px14,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: Dimensions.px28,
                              color: ColorConstants.dootxBorderGray,
                            ),
                            PopupMenuButton<String>(
                              onSelected: viewModel.onUnitSelected,
                              itemBuilder: (_) => viewModel.units
                                  .map(
                                    (u) =>
                                        PopupMenuItem(value: u, child: Text(u)),
                                  )
                                  .toList(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.px14,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      viewModel.capacityUnit,
                                      style: AppTextStyles.mediumText(
                                        fontSize: Dimensions.px14,
                                        color: ColorConstants.dootxDarkText,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: ColorConstants.dootxMutedGray,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LocationInputField(
                        label: StringConstants.baseLocation,
                        hint: StringConstants.pickupLocationHint,
                        icon: Icons.location_on_outlined,
                        iconColor: ColorConstants.dootxOrange,
                        controller: viewModel.baseLocationController,
                        pickerTitle: StringConstants.selectBaseLocation,
                        requiredField: true,
                        onLocationSelected: viewModel.onBaseLocationSelected,
                      ),
                      const SizedBox(height: Dimensions.px24),
                      Text(
                        'Vehicle rate',
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const Divider(height: Dimensions.px24),
                      LabeledIconField(
                        label: 'Vehicle category',
                        hint: 'e.g. Tanker',
                        controller: viewModel.vehicleCategoryController,
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Container length',
                        hint: '100.00',
                        controller: viewModel.containerLengthController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Max weight (ton)',
                        hint: '100',
                        controller: viewModel.maxWeightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Base km',
                        hint: '10',
                        controller: viewModel.baseKmController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Base fare',
                        hint: '0',
                        controller: viewModel.baseFareController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Per km rate',
                        hint: '80',
                        controller: viewModel.perKmRateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'PTL load',
                        hint: 'Part load',
                        controller: viewModel.ptlLoadController,
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'PTL rate',
                        hint: '0',
                        controller: viewModel.ptlRateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px16),
                      LabeledIconField(
                        label: 'Owner margin',
                        hint: '0',
                        controller: viewModel.ownerMarginController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      if (viewModel.editing == null) ...[
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: 'Operating PIN Code *',
                          hint: '6-digit PIN code',
                          controller: viewModel.operatingPincodeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                        ),
                      ],
                      const SizedBox(height: Dimensions.px24),
                      Text(
                        StringConstants.rcDetails,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px15,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const Divider(height: Dimensions.px24),
                      LabeledIconField(
                        label: viewModel.editing == null
                            ? '${StringConstants.vehicleRcNumber} *'
                            : StringConstants.vehicleRcNumber,
                        hint: StringConstants.enterRcNumber,
                        controller: viewModel.rcNumberController,
                      ),
                      if (viewModel.editing == null) ...[
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: 'Insurance Expiry *',
                          hint: 'MM-dd-yyyy',
                          controller: viewModel.insuranceExpiryController,
                          readOnly: true,
                          onTap: () => viewModel.pickExpiryDate(
                            context,
                            isInsurance: true,
                          ),
                          suffix: const Icon(
                            Icons.calendar_today_outlined,
                            size: Dimensions.px18,
                          ),
                        ),
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: 'Permit Expiry *',
                          hint: 'MM-dd-yyyy',
                          controller: viewModel.permitExpiryController,
                          readOnly: true,
                          onTap: () => viewModel.pickExpiryDate(
                            context,
                            isInsurance: false,
                          ),
                          suffix: const Icon(
                            Icons.calendar_today_outlined,
                            size: Dimensions.px18,
                          ),
                        ),
                      ],
                      const SizedBox(height: Dimensions.px14),
                      Row(
                        children: [
                          Expanded(
                            child: DashedUploadBox(
                              label: viewModel.editing == null
                                  ? '${StringConstants.uploadRcFront} *'
                                  : StringConstants.uploadRcFront,
                              icon: Icons.badge_outlined,
                              isUploaded: viewModel.rcFrontUploaded,
                              fileName: viewModel.rcFrontFile?.name,
                              onTap: viewModel.pickRcFront,
                            ),
                          ),
                          const SizedBox(width: Dimensions.px12),
                          Expanded(
                            child: DashedUploadBox(
                              label: viewModel.editing == null
                                  ? '${StringConstants.uploadRcBack} *'
                                  : StringConstants.uploadRcBack,
                              icon: Icons.badge_outlined,
                              isUploaded: viewModel.rcBackUploaded,
                              fileName: viewModel.rcBackFile?.name,
                              onTap: viewModel.pickRcBack,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        'Upload clear photos of original documents.',
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px11,
                          color: ColorConstants.dootxMutedGray,
                        ),
                      ),
                      if (viewModel.editing == null) ...[
                        const SizedBox(height: Dimensions.px16),
                        LabeledIconField(
                          label: 'Remarks',
                          hint: 'Add remarks (optional)',
                          controller: viewModel.remarksController,
                          maxLines: 3,
                        ),
                        const SizedBox(height: Dimensions.px14),
                        Text(
                          'Source: Mobile',
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px12,
                            color: ColorConstants.dootxTextGray,
                          ),
                        ),
                      ],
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
                      label: StringConstants.saveVehicle,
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
                      onTap: viewModel.saveVehicle,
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
