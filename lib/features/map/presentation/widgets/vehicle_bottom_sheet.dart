import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../fleet/domain/entities/vehicle.dart';

class VehicleBottomSheet extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onClose;

  const VehicleBottomSheet({
    required this.vehicle,
    required this.onClose,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = AppColors.statusColor(vehicle.status);
    final Color batteryColor = AppColors.batteryColor(vehicle.batteryPct);

    return Container(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 32.0),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag indicator line at top
          Center(
            child: Container(
              width: 38.0,
              height: 4.0,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
          ),
          const SizedBox(height: 16.0),

          // Header: Icon + ID + Status
          Row(
            children: [
              Container(
                width: 42.0,
                height: 42.0,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.electric_car, color: statusColor, size: 20.0),
              ),
              const SizedBox(width: 12.0),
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
                  ],
                ),
              ),
              StatusBadge(status: vehicle.status),
            ],
          ),
          const SizedBox(height: 20.0),

          // Battery Status indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Battery status',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textSecondary)),
              Text(
                '${vehicle.batteryPct}%',
                style: AppTextStyles.labelMedium
                    .copyWith(color: batteryColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          ClipRRect(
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
          const SizedBox(height: 20.0),

          // Location summary
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: AppColors.textMuted, size: 16.0),
              const SizedBox(width: 6.0),
              Text(
                'Coords: ${vehicle.latitude.toStringAsFixed(4)}, ${vehicle.longitude.toStringAsFixed(4)}',
                style: AppTextStyles.bodySmall,
              ),
              const Spacer(),
              const Icon(Icons.history, color: AppColors.textMuted, size: 16.0),
              const SizedBox(width: 6.0),
              Text(
                'Just updated',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          // Button Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onClose,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    side: const BorderSide(color: AppColors.border, width: 1.0),
                  ),
                  child: Text(
                    'Close',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    onClose(); // close sheet first
                    context.push('/fleet/${vehicle.id}'); // push detail screen
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                  ),
                  child: Text(
                    'View Details',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.scaffoldBg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
