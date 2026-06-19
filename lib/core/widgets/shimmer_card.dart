import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';

class ShimmerCard extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ShimmerCard({
    required this.height, super.key,
    this.width,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
      ),
    );
  }
}

class ShimmerVehicleCard extends StatelessWidget {
  const ShimmerVehicleCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      period: const Duration(milliseconds: 1500),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        margin: const EdgeInsets.only(bottom: 12.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: Row(
          children: [
            // Vehicle Circle Placeholder
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16.0),
            // Middle Column details placeholder
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6.0),
                  Container(
                    width: 140,
                    height: 12,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10.0),
                  // Battery level indicator placeholder
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 6,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: 30,
                        height: 12,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      Container(
                        width: 70,
                        height: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 12.0),
                      Container(
                        width: 90,
                        height: 10,
                        color: Colors.white,
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(width: 16.0),
            // Chevron arrow placeholder
            Container(
              width: 20,
              height: 20,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class ShimmerStatCard extends StatelessWidget {
  const ShimmerStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      period: const Duration(milliseconds: 1500),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          final double height = constraints.maxHeight;

          // Mirror actual StatCard layout parameters
          final double topSpacing = height > 100 ? 10.0 : 4.0;
          final double iconSize = height > 100 ? 32.0 : 24.0;
          final double statHeight = height > 100 ? 32.0 : 24.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Icon placeholder
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Trend badge placeholder
                  if (height > 80)
                    Container(
                      width: 32,
                      height: 12,
                      color: Colors.white,
                    ),
                ],
              ),
              SizedBox(height: topSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Large stat placeholder
                    Container(
                      width: 60,
                      height: statHeight,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 2.0),
                    // Muted label placeholder
                    Container(
                      width: 80,
                      height: 10,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class ShimmerListView extends StatelessWidget {
  final int count;

  const ShimmerListView({
    super.key,
    this.count = 5,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (context, index) => const ShimmerVehicleCard(),
    );
  }
}

class ShimmerFilterChipsRow extends StatelessWidget {
  const ShimmerFilterChipsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final List<double> widths = [48.0, 84.0, 72.0, 80.0, 68.0];
    return SizedBox(
      height: 38.0,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widths.length,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        separatorBuilder: (context, index) => const SizedBox(width: 8.0),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: AppColors.surface,
            highlightColor: AppColors.surfaceLight,
            period: const Duration(milliseconds: 1500),
            child: Container(
              width: widths[index],
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(color: AppColors.border, width: 1.0),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ShimmerMapScreen extends StatelessWidget {
  const ShimmerMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Shimmering abstract grid map background
        Positioned.fill(
          child: Shimmer.fromColors(
            baseColor: AppColors.scaffoldBg,
            highlightColor: AppColors.surface,
            period: const Duration(milliseconds: 1800),
            child: CustomPaint(
              painter: const _ShimmerMapGridPainter(),
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
        ),
        // 2. Shimmering floating top banner
        Positioned(
          top: 56.0,
          left: 16.0,
          right: 16.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: Shimmer.fromColors(
              baseColor: AppColors.surface,
              highlightColor: AppColors.surfaceLight,
              child: Row(
                children: [
                  Container(
                    width: 30.0,
                    height: 30.0,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100.0,
                          height: 14.0,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 6.0),
                        Container(
                          width: 180.0,
                          height: 10.0,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 60.0,
                    height: 20.0,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 3. Shimmering pins on the map
        const Positioned(
          left: 100,
          top: 250,
          child: _ShimmerPin(),
        ),
        const Positioned(
          right: 80,
          top: 380,
          child: _ShimmerPin(),
        ),
        const Positioned(
          left: 150,
          bottom: 220,
          child: _ShimmerPin(),
        ),
      ],
    );
  }
}

class _ShimmerPin extends StatelessWidget {
  const _ShimmerPin();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: AppColors.surfaceLight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32.0,
            height: 32.0,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 8.0,
            height: 10.0,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _ShimmerMapGridPainter extends CustomPainter {
  const _ShimmerMapGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.15)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    final double w = size.width;
    final double h = size.height;

    // Diagonal/horizontal streets
    path.moveTo(0, h * 0.15);
    path.lineTo(w, h * 0.25);
    
    path.moveTo(0, h * 0.45);
    path.lineTo(w, h * 0.35);

    path.moveTo(0, h * 0.7);
    path.lineTo(w, h * 0.85);

    // Vertical streets
    path.moveTo(w * 0.2, 0);
    path.lineTo(w * 0.35, h);

    path.moveTo(w * 0.75, 0);
    path.lineTo(w * 0.6, h);

    path.moveTo(w * 0.5, 0);
    path.lineTo(w * 0.8, h);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
