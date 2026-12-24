import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import '../../presentation/widgets/custom_widgets/custom_button.dart';
import '../../presentation/widgets/custom_widgets/custom_snack_bar.dart';
import '../constants/app_constants.dart';
import '../constants/constant_imports.dart';
import '../constants/icon_constants.dart';
import 'helper_imports.dart';

class AppHelper {
  static void dismissKeyboard() {
    final currentFocus = FocusScope.of(
      AppConstants.globalNavKey.currentContext!,
    );
    if (!currentFocus.hasPrimaryFocus) {
      currentFocus.unfocus();
    }
  }

  /// parse only set availability time for show on ui
  static String parseTime(String time) {
    try {
      // Parse the input time string
      final inputFormat = DateFormat('HH:mm');
      final dateTime = inputFormat.parse(time);

      // Format the parsed time to 12-hour format with AM/PM
      final outputFormat = DateFormat('hh:mm a');
      return outputFormat.format(dateTime);
    } catch (e) {
      return 'Invalid time format';
    }
  }

  static void dismissSnackBar({BuildContext? context}) {
    final messenger = AppConstants.scaffoldMessengerKey.currentState;
    if (messenger != null) {
      messenger.hideCurrentSnackBar();
    }

    final ctx = context ?? AppConstants.globalNavKey.currentContext;
    if (ctx != null) {
      ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
    }
  }

  static void showSnackBar({
    BuildContext? context,
    required String message,
    TextStyle? style,
    double? height,
    bool isError = false,
  }) {
    if (message.isEmpty) return;

    final overlay =
        (context == null ? null : Overlay.maybeOf(context)) ??
        AppConstants.globalNavKey.currentState?.overlay;
    if (overlay == null) {
      throw StateError('Cannot show a snack bar without an app overlay.');
    }
    final snackBar = isError
        ? CustomSnackBar.error(message: message)
        : CustomSnackBar.success(message: message);

    showTopSnackBar(
      overlay,
      snackBar,
      displayDuration: const Duration(seconds: 3),
    );
  }

  static void showErrorSnackBar({
    BuildContext? context,
    required String message,
  }) {
    showSnackBar(context: context, message: message, isError: true);
  }

  static bool isAndroid() {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  static bool isIOS() {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Resolves platform-specific IAP disclaimer copy (Google Play vs App Store).
  static String billingDisclaimer(String baseKey) {
    final platformKey = isAndroid() ? '${baseKey}_android' : '${baseKey}_ios';
    return platformKey.tr();
  }

  /// Non-platform IAP disclaimer copy shared across Android and iOS.
  static String iapDisclaimer(String baseKey) {
    return baseKey.tr();
  }

  static Future<XFile?> getImage(ImageSource source) async {
    try {
      return await ImagePicker().pickImage(source: source);
    } on PlatformException catch (e) {
      debugPrint('Failed to pick image: $e');
      return null;
    }
  }

  static Future<void> showSimpleDialogue<T>({
    bool showOkayButton = false,
    bool showIcon = false,
    bool showNoButton = false,
    String cancelBtnTitle = 'cancel',
    String okBtnTitle = 'Ok',
    String title = 'Alert',
    String message = '',
    TextEditingController? textController,
    final VoidCallback? onTap,
  }) async {
    await showDialog<T>(
      barrierDismissible: false,
      context: AppConstants.globalNavKey.currentContext!,
      builder: (context) {
        return SingleChildScrollView(
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: SizeHelper.getDeviceWidth(context) / Dimensions.px1,
                  decoration: BoxDecoration(
                    color: ColorConstants.white,
                    borderRadius: BorderRadius.circular(Dimensions.px10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.px20,
                      horizontal: Dimensions.px20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const SizedBox(height: Dimensions.px20),
                        if (showIcon)
                          const Icon(
                            Icons.done,
                            size: Dimensions.px40,
                            color: ColorConstants.radicalRed,
                          ),
                        const SizedBox(height: Dimensions.px10),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.semiBoldText(
                            fontSize: Dimensions.px22,
                          ),
                        ),
                        const SizedBox(height: Dimensions.px10),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.regularText(
                            fontSize: Dimensions.px16,
                          ),
                        ),
                        const SizedBox(height: Dimensions.px15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            if (showNoButton)
                              Expanded(
                                child: CustomButton(
                                  height: Dimensions.px45,
                                  style: AppTextStyles.semiBoldText(
                                    fontSize: Dimensions.px16,
                                    color: ColorConstants.white,
                                  ),
                                  label: cancelBtnTitle,
                                  btnColor: ColorConstants.blue,
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            if (showOkayButton && showNoButton) SizeHelper.w2(),
                            if (showOkayButton)
                              Expanded(
                                child: CustomButton(
                                  height: Dimensions.px45,
                                  style: AppTextStyles.semiBoldText(
                                    fontSize: Dimensions.px16,
                                    color: ColorConstants.white,
                                  ),
                                  label: okBtnTitle,
                                  btnColor: ColorConstants.blue,
                                  onTap: onTap,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: Dimensions.px10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget imageWithLoader({
    required String imageUrl,
    double? height,
    double? width,
    double? radius,
    BoxFit? fit,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? Dimensions.px55),
      child: Image.network(
        imageUrl,
        loadingBuilder:
            (
              BuildContext context,
              Widget child,
              ImageChunkEvent? loadingProgress,
            ) {
              if (loadingProgress == null) {
                return child;
              } else {
                return SizedBox(
                  height: height ?? Dimensions.px75,
                  width: width ?? Dimensions.px75,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                          : null,
                    ),
                  ),
                );
              }
            },
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            IconConstants.profileIconMain,
            width: Dimensions.px75,
            height: Dimensions.px75,
          );
        },
        height: height ?? Dimensions.px75,
        width: width ?? Dimensions.px75,
        fit: fit ?? BoxFit.cover,
      ),
    );
  }

  static imageMemoryWithLoader({
    required Uint8List image,
    double? height,
    double? width,
    double? radius,
    BoxFit? fit,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? Dimensions.px55),
      child: Image.memory(
        image,
        // loadingBuilder: (BuildContext context, Widget child,
        //     ImageChunkEvent? loadingProgress) {
        //   if (loadingProgress == null) {
        //     return child;
        //   } else {
        //     return SizedBox(
        //       height: height ?? Dimensions.px75,
        //       width: width ?? Dimensions.px75,
        //       child: Center(
        //         child: CircularProgressIndicator(
        //           value: loadingProgress.expectedTotalBytes != null
        //               ? loadingProgress.cumulativeBytesLoaded /
        //                   (loadingProgress.expectedTotalBytes ?? 1)
        //               : null,
        //         ),
        //       ),
        //     );
        //   }
        // },
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.error);
        },
        height: height ?? Dimensions.px75,
        width: width ?? Dimensions.px75,
        fit: fit ?? BoxFit.cover,
      ),
    );
  }

  static calculateAge(String? dateOfBirth) {
    if (dateOfBirth != null) {
      DateTime dob = DateTime.parse(dateOfBirth).toLocal();

      DateTime today = DateTime.now();
      int age = today.year - dob.year;

      // Adjust if the birthday hasn't occurred yet this year
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }

      return age;
    }

    return '--';
  }

  static showTitleProfessional({required String title}) {
    String? titleText;
    Color? titleColor;

    switch (title) {
      case 'confirmed':
        titleText = 'Upcoming Appointment';
        titleColor = ColorConstants.black;
        break;
      case 'started':
        titleText = 'Ongoing Appointment';
        titleColor = ColorConstants.black;
        break;
      case 'Completed':
        titleText = 'Appointment Completed';
        titleColor = ColorConstants.secondaryColor;
        break;
      case 'user cancel':
        titleText = 'Appointment Cancelled';
        titleColor = ColorConstants.primaryAppColor;
        break;
      case 'professional cancel':
        titleText = 'Professional Cancelled';
        titleColor = ColorConstants.primaryAppColor;
        break;
      default:
        titleText = '';
        titleColor = ColorConstants.white;
    }
    return [titleText, titleColor];
  }

  static showTitleUser({required String title}) {
    String? titleText;
    Color? titleColor;

    switch (title) {
      case 'confirmed':
        titleText = 'Confirmed';
        titleColor = ColorConstants.secondaryColor;
        break;
      case 'started':
        titleText = 'Ongoing Appointment';
        titleColor = ColorConstants.blueGreyish;
        break;
      case 'completed':
        titleText = 'Appointment Completed';
        titleColor = ColorConstants.secondaryColor;
        break;
      case 'user cancel':
        titleText = 'Appointment Cancelled';
        titleColor = ColorConstants.primaryAppColor;
        break;
      case 'professional cancel':
        titleText = 'Professional Cancelled';
        titleColor = ColorConstants.primaryAppColor;
        break;

      case 'pending':
        titleText = 'Pending';
        titleColor = ColorConstants.primaryAppColor;
        break;

      case 're schedule':
        titleText = 'Rescheduled';
        titleColor = ColorConstants.black;
        break;
      default:
        titleText = '';
        titleColor = ColorConstants.white;
    }
    return [titleText, titleColor];
  }
}
