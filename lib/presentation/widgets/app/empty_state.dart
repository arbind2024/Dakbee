import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.px24,
        vertical: Dimensions.px32,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: ColorConstants.dootxMutedGray),
          const SizedBox(height: Dimensions.px12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.boldText(
              fontSize: Dimensions.px16,
              color: ColorConstants.dootxDarkText,
            ),
          ),
          const SizedBox(height: Dimensions.px6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.regularText(
              fontSize: Dimensions.px13,
              color: ColorConstants.dootxTextGray,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: Dimensions.px16),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.error_outline,
      title: 'Something went wrong',
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}

class LoadingStateView extends StatelessWidget {
  final String label;

  const LoadingStateView({super.key, this.label = 'Loading...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.px32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: Dimensions.px12),
            Text(
              label,
              style: AppTextStyles.regularText(
                fontSize: Dimensions.px13,
                color: ColorConstants.dootxTextGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConfirmSheet {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    bool destructive = false,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px18,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: AppTextStyles.regularText(
                  fontSize: Dimensions.px14,
                  color: ColorConstants.dootxTextGray,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Go back'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: destructive
                            ? ColorConstants.persianRed
                            : ColorConstants.dootxOrange,
                        foregroundColor: ColorConstants.white,
                        elevation: 0,
                      ),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    return result == true;
  }
}
