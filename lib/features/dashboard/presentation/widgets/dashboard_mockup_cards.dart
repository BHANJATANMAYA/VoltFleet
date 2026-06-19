import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

// 1. Custom Battery Cylinder Graphic Card
class VehicleBatteryCard extends StatelessWidget {
  final int percentage;
  final String rangeText;
  final String lastCharged;
  final String statusText;
  final String powerText;

  const VehicleBatteryCard({
    required this.percentage,
    required this.rangeText,
    required this.lastCharged,
    required this.statusText,
    required this.powerText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color batteryColor = AppColors.batteryColor(percentage);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Battery',
                style: AppTextStyles.headingMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.0,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18.0,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 2.0),
          Text(
            lastCharged,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 10.0,
            ),
          ),
          const SizedBox(height: 14.0),

          // Central Battery Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Battery Cylinder
              BatteryCylinder(
                ratio: percentage / 100.0,
                color: batteryColor,
              ),
              const SizedBox(width: 14.0),
              // Battery Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          rangeText.split(' ').first,
                          style: AppTextStyles.statNumber.copyWith(
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 2.0),
                        Text(
                          'km',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        Text(
                          '$percentage%',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.0,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          powerText,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 10.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),

          // Subtitle Status
          Text(
            statusText,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 11.0,
            ),
          ),
        ],
      ),
    );
  }
}

// Battery Cylinder Painter Widget
class BatteryCylinder extends StatelessWidget {
  final double ratio;
  final Color color;

  const BatteryCylinder({
    required this.ratio,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Battery Cap
        Container(
          width: 12.0,
          height: 4.0,
          decoration: const BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.vertical(top: Radius.circular(1.5)),
          ),
        ),
        // Battery Container
        Container(
          width: 32.0,
          height: 60.0,
          padding: const EdgeInsets.all(2.0),
          decoration: BoxDecoration(
            color: AppColors.scaffoldBg,
            border: Border.all(color: AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: ratio * 53.0, // max cylinder inner height is ~53px
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color,
                    color.withValues(alpha: 0.65),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(3.0),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// 2. Custom Odometer/Distance Card
class VehicleOdometerCard extends StatelessWidget {
  final String value;
  final String label;

  const VehicleOdometerCard({
    required this.value,
    required this.label,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.timeline_outlined,
                  color: Colors.blueAccent,
                  size: 16.0,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 16.0,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            value,
            style: AppTextStyles.headingLarge.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
            ),
          ),
          const SizedBox(height: 1.0),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

// 3. Custom Cabin Climate Card
class VehicleClimateCard extends StatelessWidget {
  final String value;
  final String label;

  const VehicleClimateCard({
    required this.value,
    required this.label,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_queue_outlined,
                  color: AppColors.accent,
                  size: 16.0,
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 16.0,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            value,
            style: AppTextStyles.headingLarge.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
            ),
          ),
          const SizedBox(height: 1.0),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

// 4. Charging Station Navigation Card with Grid Painter
class ChargingStationCard extends StatelessWidget {
  final VoidCallback onTap;

  const ChargingStationCard({
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 110.0,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: Stack(
          children: [
            // Map grid drawing decoration on the right
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 140.0,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(16.0)),
                child: CustomPaint(
                  painter: _MapGridPainter(),
                ),
              ),
            ),
            // Card Content
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 200.0,
                    child: Text(
                      'Find closest charging stations',
                      style: AppTextStyles.headingLarge.copyWith(
                        fontSize: 14.5,
                        height: 1.25,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                    child: Text(
                      'Get Directions',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Circular blue navigation FAB on the right
            Positioned(
              right: 16.0,
              bottom: 16.0,
              child: Container(
                width: 38.0,
                height: 38.0,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF29B6F6), Color(0xFF0286C2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x440286C2),
                      blurRadius: 6.0,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.navigation, color: Colors.white, size: 16.0),
                  onPressed: onTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Painter for drawing mock map roads and a glowing station
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    // Abstract roads
    path.moveTo(0, size.height * 0.25);
    path.lineTo(size.width, size.height * 0.45);
    
    path.moveTo(size.width * 0.25, 0);
    path.lineTo(size.width * 0.65, size.height);
    
    path.moveTo(0, size.height * 0.75);
    path.lineTo(size.width, size.height * 0.35);

    path.moveTo(size.width * 0.8, 0);
    path.lineTo(size.width * 0.35, size.height);

    canvas.drawPath(path, paint);

    // Glowing location point representation
    final dotPaint = Paint()
      ..color = Colors.blueAccent.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.4), 18.0, dotPaint);

    final corePaint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.4), 5.0, corePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
