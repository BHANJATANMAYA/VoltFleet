import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/shimmer_card.dart';
import '../bloc/fleet_bloc.dart';
import '../bloc/fleet_event.dart';
import '../bloc/fleet_state.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/vehicle_card.dart';

class FleetScreen extends StatefulWidget {
  const FleetScreen({super.key});

  @override
  State<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends State<FleetScreen> {
  late final FleetBloc _fleetBloc;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Use getIt to retrieve the instance, then watch Supabase realtime stream
    _fleetBloc = getIt<FleetBloc>()..add(const WatchFleet());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FleetBloc>(
      create: (_) => _fleetBloc,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          title: Text('Fleet Directory', style: AppTextStyles.displaySmall),
          backgroundColor: AppColors.surface,
          elevation: 0,
          shape: const Border(
            bottom: BorderSide(color: AppColors.border, width: 1.0),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
              onPressed: () => _fleetBloc.add(const RefreshFleet()),
            )
          ],
        ),
        body: Column(
          children: [
            // Search Bar Section
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: AppColors.border, width: 1.0),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Icon(Icons.search, color: AppColors.textMuted),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          _fleetBloc.add(SearchFleet(query: val));
                        },
                        style: AppTextStyles.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'Search by ID or model...',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 18.0, color: AppColors.textMuted),
                        onPressed: () {
                          _searchController.clear();
                          _fleetBloc.add(const SearchFleet(query: ''));
                          setState(() {});
                        },
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Icon(
                        Icons.tune,
                        size: 20.0,
                        color: _searchController.text.isNotEmpty ? AppColors.accent : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Horizontal Filter Chips Row
            BlocBuilder<FleetBloc, FleetState>(
              builder: (context, state) {
                if (state is FleetLoaded) {
                  return FilterChipsRow(
                    activeFilter: state.activeFilter,
                    onFilterChanged: (filter) {
                      _fleetBloc.add(FilterFleet(statusFilter: filter));
                    },
                  );
                }
                return const ShimmerFilterChipsRow();
              },
            ),
            const SizedBox(height: 12.0),

            // Expanded ListView of vehicles
            Expanded(
              child: BlocBuilder<FleetBloc, FleetState>(
                builder: (context, state) {
                  if (state is FleetLoading || state is FleetInitial) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: ShimmerListView(count: 6),
                    );
                  } else if (state is FleetLoaded) {
                    final vehicles = state.filteredVehicles;
                    if (vehicles.isEmpty) {
                      return _buildEmptyState();
                    }
                    return ListView.builder(
                      itemCount: vehicles.length,
                      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 80.0),
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return VehicleCard(
                          vehicle: vehicle,
                          onTap: () {
                            context.push('/fleet/${vehicle.id}');
                          },
                        );
                      },
                    );
                  } else if (state is FleetError) {
                    return _buildErrorState(state.message);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: const Icon(
              Icons.electric_car_outlined,
              size: 40.0,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            'No Vehicles Found',
            style: AppTextStyles.headingMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6.0),
          Text(
            'Refine your search queries or status filter.',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48.0, color: AppColors.statusInUse),
            const SizedBox(height: 16.0),
            Text(
              'Error loading vehicles',
              style: AppTextStyles.headingMedium.copyWith(color: AppColors.statusInUse),
            ),
            const SizedBox(height: 8.0),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () => _fleetBloc.add(const WatchFleet()),
              child: const Text('Retry Connection'),
            )
          ],
        ),
      ),
    );
  }
}
