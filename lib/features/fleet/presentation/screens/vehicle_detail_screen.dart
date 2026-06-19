import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/battery_arc_painter.dart';
import '../../../../core/widgets/status_badge.dart';
import '../bloc/fleet_bloc.dart';
import '../bloc/fleet_event.dart';
import '../bloc/fleet_state.dart';
import '../widgets/battery_history_chart.dart';

class VehicleDetailScreen extends StatefulWidget {
  final String vehicleId;

  const VehicleDetailScreen({
    required this.vehicleId,
    super.key,
  });

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  late final FleetBloc _fleetBloc;

  @override
  void initState() {
    super.initState();
    // Retrieve the existing FleetBloc instance
    _fleetBloc = getIt<FleetBloc>();
    if (_fleetBloc.state is! FleetLoaded) {
      _fleetBloc.add(const WatchFleet());
    }
  }

  void _bookVehicle(String uuid) {
    _fleetBloc.add(
      UpdateVehicleStatus(
        vehicleUuid: uuid,
        status: AppConstants.statusInUse,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking request sent...'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _endTrip(String uuid) {
    // Navigate to feedback screen passing the vehicleId
    context.push(AppConstants.routeFeedback, extra: uuid);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FleetBloc>.value(
      value: _fleetBloc,
      child: BlocBuilder<FleetBloc, FleetState>(
        builder: (context, state) {
          if (state is FleetLoaded) {
            final vehicleIndex =
                state.allVehicles.indexWhere((v) => v.id == widget.vehicleId);
            if (vehicleIndex == -1) {
              return _buildErrorView('Vehicle not found.');
            }
            final vehicle = state.allVehicles[vehicleIndex];
            final Color statusColor = AppColors.statusColor(vehicle.status);

            return Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              appBar: AppBar(
                title:
                    Text(vehicle.vehicleId, style: AppTextStyles.displaySmall),
                backgroundColor: AppColors.surface,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: AppColors.textPrimary),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: StatusBadge(status: vehicle.status),
                  )
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12.0),
                    // 1. Hero Animated Icon and Circular Battery Arc
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          BatteryArcWidget(
                            batteryPct: vehicle.batteryPct,
                            size: 200,
                          ),
                          Positioned(
                            bottom: 8.0,
                            child: Hero(
                              tag: 'vehicle-icon-${vehicle.id}',
                              child: Container(
                                width: 36.0,
                                height: 36.0,
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.electric_car,
                                  color: statusColor,
                                  size: 18.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28.0),

                    // 2. Info Card with properties
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.fingerprint, 'UUID',
                              '${vehicle.id.substring(0, 8)}...'),
                          const Divider(),
                          _buildInfoRow(Icons.branding_watermark_outlined,
                              'Model Name', vehicle.model),
                          const Divider(),
                          _buildInfoRow(Icons.navigation_outlined, 'Latitude',
                              vehicle.latitude.toStringAsFixed(5)),
                          const Divider(),
                          _buildInfoRow(Icons.location_on_outlined, 'Longitude',
                              vehicle.longitude.toStringAsFixed(5)),
                          const Divider(),
                          _buildInfoRow(
                            Icons.history,
                            'Last Active',
                            DateFormat('dd MMM, hh:mm a')
                                .format(vehicle.lastUpdated.toLocal()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // 3. Action Booking Button (Active only if Available)
                    if (vehicle.status == AppConstants.statusAvailable)
                      SizedBox(
                        height: 56.0,
                        child: ElevatedButton(
                          onPressed: () => _bookVehicle(vehicle.id),
                          child: Text(
                            'Book This Vehicle',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.scaffoldBg,
                            ),
                          ),
                        ),
                      )
                    else if (vehicle.status == AppConstants.statusInUse)
                      SizedBox(
                        height: 56.0,
                        child: OutlinedButton(
                          onPressed: () => _endTrip(vehicle.id),
                          child: Text(
                            'End Trip & Leave Feedback',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12.0),
                          border:
                              Border.all(color: AppColors.border, width: 1.0),
                        ),
                        child: Center(
                          child: Text(
                            vehicle.status == AppConstants.statusCharging
                                ? 'Vehicle is Charging'
                                : 'Vehicle is Offline',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.textMuted),
                          ),
                        ),
                      ),
                    const SizedBox(height: 28.0),

                    // 4. Battery History Chart
                    Text(
                      'Battery History — Last 24 Hours',
                      style: AppTextStyles.headingMedium,
                    ),
                    const SizedBox(height: 12.0),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: BatteryHistoryChart(
                          currentBatteryPct: vehicle.batteryPct),
                    ),
                    const SizedBox(height: 28.0),

                    // 5. Trip History Mock list
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Trips',
                            style: AppTextStyles.headingMedium),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            'See All',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: AppColors.accent),
                          ),
                        ),
                      ],
                    ),
                    _buildTripHistoryList(),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            );
          } else if (state is FleetLoading) {
            return const Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              body: Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
            );
          } else if (state is FleetError) {
            return _buildErrorView(state.message);
          }
          return const Scaffold(backgroundColor: AppColors.scaffoldBg);
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 20.0),
          const SizedBox(width: 12.0),
          Text(label,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Text(
            value,
            style:
                AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildTripHistoryList() {
    const List<Map<String, String>> mockTrips = [
      {
        'date': 'Today, 10:24 AM',
        'dist': '12.4 km',
        'dur': '22 mins',
        'user': 'John Doe'
      },
      {
        'date': 'Yesterday, 04:12 PM',
        'dist': '32.1 km',
        'dur': '45 mins',
        'user': 'Sarah Connor'
      },
      {
        'date': '15 Jun, 09:05 AM',
        'dist': '8.2 km',
        'dur': '12 mins',
        'user': 'Mike Ross'
      },
      {
        'date': '14 Jun, 02:40 PM',
        'dist': '23.4 km',
        'dur': '38 mins',
        'user': 'Rachel Zane'
      },
      {
        'date': '12 Jun, 11:15 AM',
        'dist': '19.8 km',
        'dur': '30 mins',
        'user': 'Harvey Specter'
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: mockTrips.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10.0),
      itemBuilder: (context, index) {
        final trip = mockTrips[index];
        return Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.route_outlined,
                    color: AppColors.accent, size: 18.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip['date']!,
                      style: AppTextStyles.labelMedium
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      'Driver: ${trip['user']}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    trip['dist']!,
                    style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    trip['dur']!,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorView(String msg) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Center(
        child: Text(msg,
            style:
                AppTextStyles.bodyLarge.copyWith(color: AppColors.statusInUse)),
      ),
    );
  }
}
