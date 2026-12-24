import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class DashedUploadBox extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final bool isUploaded;
  final String? fileName;
  final VoidCallback onTap;
  final double height;

  const DashedUploadBox({
    super.key,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.icon = Icons.add_a_photo_outlined,
    this.isUploaded = false,
    this.fileName,
    this.height = Dimensions.px120,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: isUploaded
              ? ColorConstants.dootxSuccess
              : ColorConstants.dootxBorderGray,
        ),
        child: Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.px12),
          alignment: Alignment.center,
          child: isUploaded
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: ColorConstants.dootxSuccess,
                      size: Dimensions.px28,
                    ),
                    const SizedBox(height: Dimensions.px6),
                    Text(
                      fileName ?? 'Uploaded',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.regularText(
                        fontSize: Dimensions.px11,
                        color: ColorConstants.dootxTextGray,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: ColorConstants.dootxMutedGray,
                      size: Dimensions.px28,
                    ),
                    const SizedBox(height: Dimensions.px8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mediumText(
                        fontSize: Dimensions.px12,
                        color: ColorConstants.dootxDarkText,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: Dimensions.px4),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.regularText(
                          fontSize: Dimensions.px10,
                          color: ColorConstants.dootxMutedGray,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;

  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(Dimensions.px10),
        ),
      );

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
