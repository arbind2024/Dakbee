import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';
import '../../../core/constants/string_constants.dart';

class AppBackButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const AppBackButton({
    super.key,
    this.label = StringConstants.backToLogin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: Dimensions.px32,
              height: Dimensions.px32,
              decoration: BoxDecoration(
                color: ColorConstants.white,
                borderRadius: BorderRadius.circular(Dimensions.px6),
                border: Border.all(
                  color: ColorConstants.b2cBackIcon,
                  width: 1,
                ),
              ),
              child: CustomPaint(
                painter: _ChevronLeftPainter(color: ColorConstants.b2cBackIcon),
              ),
            ),
            const SizedBox(width: Dimensions.px10),
            Text(
              label,
              style: AppTextStyles.regularText(
                color: ColorConstants.b2cBackText,
                fontSize: Dimensions.px14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChevronLeftPainter extends CustomPainter {
  final Color color;

  _ChevronLeftPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.58, size.height * 0.30)
      ..lineTo(size.width * 0.38, size.height * 0.50)
      ..lineTo(size.width * 0.58, size.height * 0.70);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronLeftPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
