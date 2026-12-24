import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/enums/response_state_enum.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/dashed_upload_box.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'upload_document_view_model.dart';

class UploadDocumentView extends StatelessWidget {
  final String userName;
  final String documentTitle;
  final String documentId;

  const UploadDocumentView({
    super.key,
    required this.userName,
    required this.documentTitle,
    required this.documentId,
  });

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<UploadDocumentViewModel>(),
      onViewModelReady: (vm) {
        vm.init(
          userName: userName,
          documentTitle: documentTitle,
          documentId: documentId,
        );
      },
      builder: (context, viewModel, _) {
        return Scaffold(
          backgroundColor: ColorConstants.white,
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
                        'Upload ${viewModel.documentTitle}',
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px24,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        StringConstants.uploadDlSubtitle,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.px16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF6FB),
                          borderRadius: BorderRadius.circular(Dimensions.px12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              StringConstants.requirementsForApproval,
                              style: AppTextStyles.boldText(
                                fontSize: Dimensions.px14,
                                color: ColorConstants.dootxDarkText,
                              ),
                            ),
                            const SizedBox(height: Dimensions.px10),
                            _RequirementRow(
                              text: StringConstants.reqCornersVisible,
                            ),
                            _RequirementRow(text: StringConstants.reqNoGlare),
                            _RequirementRow(text: StringConstants.reqValidDoc),
                          ],
                        ),
                      ),
                      const SizedBox(height: Dimensions.px24),
                      Row(
                        children: [
                          Text(
                            StringConstants.frontSide,
                            style: AppTextStyles.boldText(
                              fontSize: Dimensions.px14,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                          const SizedBox(width: Dimensions.px8),
                          Text(
                            StringConstants.requiredLabel,
                            style: AppTextStyles.regularText(
                              fontSize: Dimensions.px12,
                              color: ColorConstants.b2cErrorRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.px10),
                      DashedUploadBox(
                        label: StringConstants.tapToCapture,
                        icon: Icons.camera_alt_outlined,
                        height: Dimensions.px130,
                        isUploaded: viewModel.frontUploaded,
                        fileName: 'front_scan.jpg • 1.8 MB',
                        onTap: viewModel.toggleFront,
                      ),
                      const SizedBox(height: Dimensions.px20),
                      Row(
                        children: [
                          Text(
                            StringConstants.backSide,
                            style: AppTextStyles.boldText(
                              fontSize: Dimensions.px14,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                          if (viewModel.backUploaded) ...[
                            const SizedBox(width: Dimensions.px8),
                            const Icon(
                              Icons.check_circle,
                              size: Dimensions.px16,
                              color: ColorConstants.dootxSuccess,
                            ),
                            const SizedBox(width: Dimensions.px4),
                            Text(
                              StringConstants.verified,
                              style: AppTextStyles.mediumText(
                                fontSize: Dimensions.px12,
                                color: ColorConstants.dootxSuccess,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: Dimensions.px10),
                      DashedUploadBox(
                        label: StringConstants.tapToCapture,
                        icon: Icons.photo_library_outlined,
                        height: Dimensions.px130,
                        isUploaded: viewModel.backUploaded,
                        fileName: 'dl_back_scan_2023.jpg • 2.4 MB',
                        onTap: viewModel.toggleBack,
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
                  label: StringConstants.continueValidation,
                  state: viewModel.isBusy
                      ? ResponseState.loading
                      : ResponseState.empty,
                  btnColor: ColorConstants.dootxOrange,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px52,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px16,
                    color: ColorConstants.white,
                  ),
                  onTap: viewModel.continueValidation,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final String text;

  const _RequirementRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.px8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            size: Dimensions.px16,
            color: ColorConstants.dootxSuccess,
          ),
          const SizedBox(width: Dimensions.px8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.dootxDarkText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
