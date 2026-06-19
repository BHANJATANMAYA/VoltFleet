import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class BatteryArcWidget extends StatefulWidget {
  final int batteryPct;
  final double size;

  const BatteryArcWidget({
    required this.batteryPct,
    super.key,
    this.size = 200.0,
  });

  @override
  State<BatteryArcWidget> createState() => _BatteryArcWidgetState();
}

class _BatteryArcWidgetState extends State<BatteryArcWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.batteryPct.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant BatteryArcWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.batteryPct != widget.batteryPct) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.batteryPct.toDouble(),
      ).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _BatteryArcPainter(
                  percentage: _animation.value,
                ),
              ),
              // Inside labels
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_animation.value.toInt()}%',
                    style: AppTextStyles.batteryText,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Battery Level',
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

class _BatteryArcPainter extends CustomPainter {
  final double percentage;

  _BatteryArcPainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double radius = math.min(size.width, size.height) / 2 - 12.0;

    final Paint bgPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 14.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Color foregroundColor = AppColors.batteryColor(percentage.toInt());
    final Paint fgPaint = Paint()
      ..color = foregroundColor
      ..strokeWidth = 14.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Glowing shadow for active battery level
    final Paint glowPaint = Paint()
      ..color = foregroundColor.withValues(alpha: 0.25)
      ..strokeWidth = 22.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    // Arc specifications: 220 degree arc at the top.
    // Start angle is in radians: 180 degrees is math.pi.
    // 220 degrees is 3.8397 radians.
    // Bottom opening gap is 140 degrees (2.443 radians) centered at bottom (90 degrees).
    // Starting angle is 90 + 70 = 160 degrees. (2.79 radians).
    const double startAngle = 160.0 * math.pi / 180.0;
    const double sweepAngle = 220.0 * math.pi / 180.0;

    // Draw background track
    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Draw filled segment
    final double activeSweepAngle = sweepAngle * (percentage / 100.0);
    if (activeSweepAngle > 0) {
      // Draw glow
      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        glowPaint,
      );
      // Draw actual arc
      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        startAngle,
        activeSweepAngle,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BatteryArcPainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}
