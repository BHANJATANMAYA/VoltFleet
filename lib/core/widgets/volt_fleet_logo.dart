import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class VoltFleetLogo extends StatelessWidget {
  final double size;
  final String heroTag;

  const VoltFleetLogo({
    super.key,
    this.size = 80.0,
    this.heroTag = 'voltfleet-logo',
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Radial glow behind the logo
              Container(
                width: size * 0.7,
                height: size * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.08),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      blurRadius: size * 0.4,
                      spreadRadius: size * 0.1,
                    )
                  ],
                ),
              ),
              CustomPaint(
                size: Size(size, size),
                painter: _LogoPainter(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;

    // Geometric constants representing the folded lightning bolt logo
    final double gap = 0.015 * w;
    final double overlap = 0.08 * h;
    final double sizeX = 0.42 * w;
    final double sizeY = 0.42 * h;
    final double r = 0.06 * w; // Rounding radius

    // 1. Draw Top-Left Shape (Bright solid green)
    final Paint leftPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path leftPath = Path();
    final double p1x = cx - gap;
    final double p1y = cy - sizeY;
    final double p2x = cx - gap - sizeX;
    final double p2y = cy + overlap;
    final double p3x = cx - gap;
    final double p3y = cy + overlap;

    leftPath.moveTo(p1x, p1y + r * 2.5);
    leftPath.lineTo(p3x, p3y - r);
    leftPath.quadraticBezierTo(p3x, p3y, p3x - r, p3y);
    leftPath.lineTo(p2x + r * 2, p2y);
    leftPath.quadraticBezierTo(p2x, p2y, p2x + r * 0.7, p2y - r * 1.5);
    leftPath.lineTo(p1x - r * 0.7, p1y + r * 1.5);
    leftPath.quadraticBezierTo(p1x, p1y, p1x, p1y + r * 2.5);
    leftPath.close();

    // Subtle glow under left shape
    canvas.drawPath(
      leftPath,
      Paint()
        ..color = AppColors.accent.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );
    canvas.drawPath(leftPath, leftPaint);

    // 2. Draw Bottom-Right Shape (Gradient green with fold depth)
    final Paint rightPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF00E676), // Bright green (shares center seam)
          Color(0xFF00964F), // Darker forest green (depth on right)
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(
          Rect.fromLTWH(cx + gap, cy - overlap, sizeX, sizeY + overlap))
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Path rightPath = Path();
    final double q1x = cx + gap;
    final double q1y = cy - overlap;
    final double q2x = cx + gap + sizeX;
    final double q2y = cy - overlap;
    final double q3x = cx + gap;
    final double q3y = cy + sizeY;

    rightPath.moveTo(q3x, q3y - r * 2.5);
    rightPath.lineTo(q1x, q1y + r);
    rightPath.quadraticBezierTo(q1x, q1y, q1x + r, q1y);
    rightPath.lineTo(q2x - r * 2, q2y);
    rightPath.quadraticBezierTo(q2x, q2y, q2x - r * 0.7, q2y + r * 1.5);
    rightPath.lineTo(q3x + r * 0.7, q3y - r * 1.5);
    rightPath.quadraticBezierTo(q3x, q3y, q3x, q3y - r * 2.5);
    rightPath.close();

    // Subtle glow under right shape
    canvas.drawPath(
      rightPath,
      Paint()
        ..color = const Color(0xFF00E676).withValues(alpha: 0.2)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );
    canvas.drawPath(rightPath, rightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
