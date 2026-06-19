import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class BatteryHistoryChart extends StatelessWidget {
  final int currentBatteryPct;

  const BatteryHistoryChart({
    required this.currentBatteryPct,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Generate realistic historical battery percentages for last 24h
    // (Decays then charges up if it was plugged in)
    final List<FlSpot> spots = [];
    double pct = currentBatteryPct.toDouble();

    for (int i = 24; i >= 0; i--) {
      // Simulate decay of 1.5% per hour. If charging, build charge back.
      final double hour = (24 - i).toDouble();
      spots.add(FlSpot(hour, pct));

      // Dynamic shift
      if (pct > 20) {
        pct = pct - 0.8; // gradual discharge
      } else {
        pct = pct + 12; // simulated quick charge cycle
      }
      if (pct > 100) pct = 100;
      if (pct < 0) pct = 0;
    }

    // Reverse list to match timeline progression (left = 24h ago, right = now)
    final List<FlSpot> orderedSpots = spots.reversed.toList();
    // Normalize coordinates
    final List<FlSpot> normalizedSpots = [];
    for (int i = 0; i < orderedSpots.length; i++) {
      normalizedSpots.add(FlSpot(i.toDouble(), orderedSpots[i].y));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return LineChart(
                _getChartData(normalizedSpots, value),
              );
            },
          ),
        ),
      ],
    );
  }

  LineChartData _getChartData(List<FlSpot> spots, double animValue) {
    final List<FlSpot> animatedSpots = spots.map((s) {
      return FlSpot(s.x, s.y * animValue);
    }).toList();

    return LineChartData(
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => AppColors.surface,
          tooltipBorder: const BorderSide(color: AppColors.border, width: 1.0),
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              return LineTooltipItem(
                'Battery: ${barSpot.y.toInt()}%',
                AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 20,
        getDrawingHorizontalLine: (value) {
          return const FlLine(
            color: Color(0xFF1E2A45),
            strokeWidth: 1,
            dashArray: [5, 5],
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 6,
            getTitlesWidget: (value, meta) {
              final int h = 24 - value.toInt();
              if (h == 0) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text('Now',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                );
              }
              if (h % 6 == 0) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text('-${h}h',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 20,
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 12.0,
                child: Text(
                  '${value.toInt()}%',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textMuted),
                ),
              );
            },
            reservedSize: 40,
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: 24,
      minY: 0,
      maxY: 100,
      lineBarsData: [
        LineChartBarData(
          spots: animatedSpots,
          isCurved: true,
          curveSmoothness: 0.35,
          color: AppColors.accent,
          barWidth: 3.0,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.accent.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }
}
