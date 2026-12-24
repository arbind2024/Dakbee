import 'package:flutter/material.dart';

import '../../core/constants/constant_imports.dart';
import '../../core/di/injector.dart';
import '../../core/utils/base_view.dart';
import '../widgets/custom_widgets/custom_button.dart';
import '../widgets/registration/registration_app_bar.dart';
import 'verification_checklist_view_model.dart';

class VerificationChecklistView extends StatelessWidget {
  final String userName;

  const VerificationChecklistView({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return BaseView.reactive(
      viewModelBuilder: () => injector<VerificationChecklistViewModel>(),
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
                        StringConstants.completeVerification,
                        style: AppTextStyles.boldText(
                          fontSize: Dimensions.px24,
                          color: ColorConstants.dootxDarkText,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px8),
                      Text(
                        StringConstants.completeVerificationSubtitle,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px14,
                          color: ColorConstants.dootxTextGray,
                        ),
                      ),
                      const SizedBox(height: Dimensions.px20),
                      ...viewModel.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: Dimensions.px12,
                          ),
                          child: _VerificationCard(
                            item: item,
                            onAction: () => viewModel.onItemAction(item),
                          ),
                        ),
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
                  label: '${StringConstants.goToDashboard} →',
                  btnColor: ColorConstants.dootxOrange,
                  borderRadius: Dimensions.px12,
                  height: Dimensions.px52,
                  style: AppTextStyles.boldText(
                    fontSize: Dimensions.px16,
                    color: ColorConstants.white,
                  ),
                  onTap: viewModel.finishSetup,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final VerificationItem item;
  final VoidCallback onAction;

  const _VerificationCard({required this.item, required this.onAction});

  Color get _barColor {
    switch (item.status) {
      case VerificationStatus.verified:
        return ColorConstants.dootxSuccess;
      case VerificationStatus.pending:
        return ColorConstants.dootxOrange;
      case VerificationStatus.actionRequired:
        return ColorConstants.b2cErrorRed;
    }
  }

  String get _statusText {
    switch (item.status) {
      case VerificationStatus.verified:
        return StringConstants.verified;
      case VerificationStatus.pending:
        return StringConstants.pendingVerification;
      case VerificationStatus.actionRequired:
        return StringConstants.actionRequired;
    }
  }

  IconData get _statusIcon {
    switch (item.status) {
      case VerificationStatus.verified:
        return Icons.check_circle;
      case VerificationStatus.pending:
        return Icons.remove_circle_outline;
      case VerificationStatus.actionRequired:
        return Icons.error_outline;
    }
  }

  IconData get _leadingIcon {
    switch (item.iconKey) {
      case 'phone':
        return Icons.phone_android;
      case 'id':
        return Icons.badge_outlined;
      case 'pan':
        return Icons.credit_card;
      case 'dl':
        return Icons.drive_eta_outlined;
      case 'rc':
        return Icons.description_outlined;
      default:
        return Icons.account_balance_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = item.status == VerificationStatus.verified;
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(Dimensions.px12),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: Dimensions.px5,
              decoration: BoxDecoration(
                color: _barColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(Dimensions.px12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.px14),
                child: Row(
                  children: [
                    Container(
                      width: Dimensions.px40,
                      height: Dimensions.px40,
                      decoration: BoxDecoration(
                        color: ColorConstants.dootxFieldBg,
                        borderRadius: BorderRadius.circular(Dimensions.px10),
                      ),
                      child: Icon(
                        _leadingIcon,
                        color: ColorConstants.dootxDarkText,
                        size: Dimensions.px20,
                      ),
                    ),
                    const SizedBox(width: Dimensions.px12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: AppTextStyles.boldText(
                              fontSize: Dimensions.px14,
                              color: ColorConstants.dootxDarkText,
                            ),
                          ),
                          const SizedBox(height: Dimensions.px4),
                          Row(
                            children: [
                              Icon(
                                _statusIcon,
                                size: Dimensions.px14,
                                color: _barColor,
                              ),
                              const SizedBox(width: Dimensions.px4),
                              Flexible(
                                child: Text(
                                  _statusText,
                                  style: AppTextStyles.regularText(
                                    fontSize: Dimensions.px12,
                                    color: _barColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Dimensions.px8),
                    GestureDetector(
                      onTap: onAction,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.px14,
                          vertical: Dimensions.px8,
                        ),
                        decoration: BoxDecoration(
                          color: isVerified
                              ? ColorConstants.white
                              : ColorConstants.dootxOrange,
                          borderRadius: BorderRadius.circular(Dimensions.px8),
                          border: Border.all(
                            color: isVerified
                                ? ColorConstants.dootxBorderGray
                                : ColorConstants.dootxOrange,
                          ),
                        ),
                        child: Text(
                          isVerified
                              ? StringConstants.view
                              : StringConstants.uploadDocument,
                          style: AppTextStyles.boldText(
                            fontSize: Dimensions.px12,
                            color: isVerified
                                ? ColorConstants.dootxDarkText
                                : ColorConstants.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
