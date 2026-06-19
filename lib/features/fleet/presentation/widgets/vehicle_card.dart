import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/vehicle.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;

  const VehicleCard({
    required this.vehicle,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = AppColors.statusColor(vehicle.status);
    final Color batteryColor = AppColors.batteryColor(vehicle.batteryPct);

    // Format last updated duration
    final String timeAgo = _getTimeAgo(vehicle.lastUpdated);

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Hero-wrapped Vehicle Icon Circle
                Hero(
                  tag: 'vehicle-icon-${vehicle.id}',
                  child: Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.electric_car,
                      color: statusColor,
                      size: 22.0,
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),

                // Vehicle Details Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.vehicleId,
                        style: AppTextStyles.headingMedium
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        vehicle.model,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 10.0),

                      // Battery Level row
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3.0),
                              child: SizedBox(
                                height: 6.0,
                                child: LinearProgressIndicator(
                                  value: vehicle.batteryPct / 100.0,
                                  color: batteryColor,
                                  backgroundColor: AppColors.border,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Text(
                            '${vehicle.batteryPct}%',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: batteryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10.0),

                      // Status Badge and Last Seen
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(status: vehicle.status),
                          Text(
                            'Seen: $timeAgo',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12.0),

                // Chevron right
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 20.0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final Duration diff = DateTime.now().difference(dateTime.toLocal());
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
