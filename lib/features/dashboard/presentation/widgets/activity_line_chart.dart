import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/dashboard_stats.dart';

class ActivityLineChart extends StatelessWidget {
  final List<FleetActivityPoint> data;

  const ActivityLineChart({
    required this.data,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return LineChart(
                _getChartData(value),
              );
            },
          ),
        ),
        const SizedBox(height: 16.0),
        // Custom Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(AppColors.chartGreen, 'Trips Completed'),
            const SizedBox(width: 24.0),
            _buildLegendItem(AppColors.chartAmber, 'Charging Sessions'),
          ],
        )
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          label,
          style:
              AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  LineChartData _getChartData(double animationValue) {
    // Convert data to spots. Animate Y value based on animationValue
    final List<FlSpot> tripsSpots = [];
    final List<FlSpot> chargingSpots = [];

    for (int i = 0; i < data.length; i++) {
      tripsSpots
          .add(FlSpot(i.toDouble(), data[i].trips.toDouble() * animationValue));
      chargingSpots.add(FlSpot(
          i.toDouble(), data[i].chargingSessions.toDouble() * animationValue));
    }

    return LineChartData(
      lineTouchData: LineTouchData(
        handleBuiltInTouches: true,
        getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
          return spotIndexes.map((spotIndex) {
            return TouchedSpotIndicatorData(
              FlLine(
                color: (barData.color ?? AppColors.accent).withValues(alpha: 0.25),
                strokeWidth: 2,
              ),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6.0,
                    color: barData.color ?? AppColors.accent,
                    strokeWidth: 2.0,
                    strokeColor: AppColors.scaffoldBg,
                  );
                },
              ),
            );
          }).toList();
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => AppColors.surface.withValues(alpha: 0.95),
          tooltipBorder: const BorderSide(color: AppColors.border, width: 1.5),
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final isTrips = barSpot.barIndex == 0;
              final val = barSpot.y.toInt();
              return LineTooltipItem(
                isTrips ? 'Trips: $val' : 'Charges: $val',
                AppTextStyles.labelSmall.copyWith(
                  color: isTrips ? AppColors.chartGreen : AppColors.chartAmber,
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
        horizontalInterval: 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.border.withValues(alpha: 0.4),
            strokeWidth: 0.5,
            dashArray: const [5, 5],
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final int index = value.toInt();
              if (index >= 0 && index < data.length) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 8.0,
                  child: Text(
                    data[index].day,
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
            interval: 5,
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
            reservedSize: 30,
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: 0,
      maxY: 25,
      lineBarsData: [
        // Line 1: Trips completed
        LineChartBarData(
          spots: tripsSpots,
          isCurved: true,
          curveSmoothness: 0.35,
          color: AppColors.chartGreen,
          barWidth: 4.0,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.chartGreen.withValues(alpha: 0.25),
                AppColors.chartGreen.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Line 2: Charging sessions
        LineChartBarData(
          spots: chargingSpots,
          isCurved: true,
          curveSmoothness: 0.35,
          color: AppColors.chartAmber,
          barWidth: 3.5,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.chartAmber.withValues(alpha: 0.18),
                AppColors.chartAmber.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
