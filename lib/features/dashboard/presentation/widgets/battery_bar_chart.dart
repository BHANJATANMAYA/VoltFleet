import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class BatteryBarChart extends StatelessWidget {
  final Map<String, int> distribution;

  const BatteryBarChart({
    required this.distribution,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> keys = distribution.keys.toList();
    final List<int> values = distribution.values.toList();

    return SizedBox(
      height: 220,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, val, child) {
          return BarChart(
            _getBarData(keys, values, val),
          );
        },
      ),
    );
  }

  BarChartData _getBarData(
      List<String> labels, List<int> values, double animVal) {
    // Dynamically calculate max value for the background rods and y-axis intervals
    final double maxVal = values.isEmpty ? 10.0 : values.reduce((a, b) => a > b ? a : b).toDouble();
    final double maxBgY = maxVal > 0 ? (maxVal * 1.2).ceilToDouble() : 10.0;
    
    // Choose clean grid interval based on peak height
    final double gridInterval = maxBgY > 10 ? (maxBgY / 5).ceilToDouble() : 2.0;

    return BarChartData(
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (group) => AppColors.surface.withValues(alpha: 0.95),
          tooltipBorder: const BorderSide(color: AppColors.border, width: 1.5),
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final Color color = rod.gradient?.colors.last ?? AppColors.accent;
            final int val = animVal > 0 ? (rod.toY / animVal).round() : 0;
            return BarTooltipItem(
              'Vehicles: $val',
              AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final int index = value.toInt();
              if (index >= 0 && index < labels.length) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 8.0,
                  child: Text(
                    labels[index],
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.textMuted),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: gridInterval,
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 12.0,
                child: Text(
                  value.toInt().toString(),
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textMuted),
                ),
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: gridInterval,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.border.withValues(alpha: 0.4),
            strokeWidth: 0.5,
            dashArray: const [5, 5],
          );
        },
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(labels.length, (index) {
        final double finalY = values[index].toDouble();
        return BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: finalY * animVal,
              gradient: _getBucketGradient(index),
              width: 22.0,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6.0)),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxBgY,
                color: AppColors.surfaceLight.withValues(alpha: 0.4),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Red to Green Gradient based on battery health
  LinearGradient _getBucketGradient(int index) {
    switch (index) {
      case 0: // 0-25%
        return const LinearGradient(
          colors: [AppColors.chartRed, Color(0xFFFF8A80)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        );
      case 1: // 26-50%
        return const LinearGradient(
          colors: [AppColors.chartAmber, Color(0xFFFFD54F)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        );
      case 2: // 51-75%
        return const LinearGradient(
          colors: [Color(0xFF8BC34A), Color(0xFFAED581)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        );
      case 3: // 76-100%
      default:
        return const LinearGradient(
          colors: [AppColors.chartGreen, Color(0xFF69F0AE)],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        );
    }
  }
}
