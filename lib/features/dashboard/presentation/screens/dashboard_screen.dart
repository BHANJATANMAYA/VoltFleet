import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/activity_line_chart.dart';
import '../widgets/battery_bar_chart.dart';
import '../widgets/dashboard_mockup_cards.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardBloc _dashboardBloc;
  int _activeCarIndex = 0;
  late final PageController _pageController;

  final List<Map<String, dynamic>> _vehicles = const [
    {
      'name': 'Volt-Mover Pro',
      'category': 'People Mover',
      'image': 'assets/images/people_mover.webp',
      'battery': 75,
      'range': '120 km',
      'lastCharged': 'Last charge 2d ago',
      'status': 'Optimal Battery Health',
      'power': '120 kW',
      'distance': '1,840 km',
      'climate': '22°C',
      'weather': 'AC Auto-Cooling',
    },
    {
      'name': 'Volt-Cart Mini',
      'category': 'Mini Cart',
      'image': 'assets/images/mini_cart.webp',
      'battery': 57,
      'range': '45 km',
      'lastCharged': 'Last charge 3h ago',
      'status': 'Eco Mode Active',
      'power': '90 kW',
      'distance': '620 km',
      'climate': '26°C',
      'weather': 'Climate Off',
    },
    {
      'name': 'Honda EV-Ster',
      'category': 'Mini Buses',
      'image': 'assets/images/mini_buses.webp',
      'battery': 14,
      'range': '12 km',
      'lastCharged': 'Last charge 2w ago',
      'status': 'Saving Mode Battery',
      'power': '120 kW',
      'distance': '1.345 km',
      'climate': '24°C',
      'weather': 'Patchy Cloudy',
    },
  ];

  @override
  void initState() {
    super.initState();
    _dashboardBloc = getIt<DashboardBloc>()..add(const LoadDashboard());
    _pageController = PageController(initialPage: _activeCarIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _dashboardBloc.add(const RefreshDashboard());
    // Wait slightly to show refresh indicator spinning
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve authenticated user name
    final authState = context.read<AuthBloc>().state;
    String adminName = 'Fleet Manager';
    if (authState is AuthAuthenticated) {
      adminName = authState.userName;
    }
    final String displayName = adminName.split(' ').first;

    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth >= 600 ? 4 : 2;
    final double childAspectRatio =
        screenWidth < 360 ? 1.05 : (screenWidth >= 600 ? 1.35 : 1.25);

    return BlocProvider<DashboardBloc>(
      create: (_) => _dashboardBloc,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppColors.accent,
          backgroundColor: AppColors.surface,
          edgeOffset: 80.0,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Transparent compact App Bar containing notifications and profile (no title)
              SliverAppBar(
                pinned: true,
                floating: false,
                toolbarHeight: 56.0,
                backgroundColor: AppColors.scaffoldBg.withValues(alpha: 0.92),
                elevation: 0,
                automaticallyImplyLeading: false,
                titleSpacing: 16.0,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Subtle Live status badge in app bar
                    Row(
                      children: [
                        const PulsingStatusDot(),
                        const SizedBox(width: 6.0),
                        Text(
                          'Telemetry Connected',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.statusAvailable,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.0,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Bell with red badge of 2 notifications
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.notifications_none_outlined,
                                color: AppColors.textSecondary,
                                size: 24.0,
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('No new notifications'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                            Positioned(
                              right: 6.0,
                              top: 6.0,
                              child: Container(
                                padding: const EdgeInsets.all(3.0),
                                decoration: const BoxDecoration(
                                  color: AppColors.statusInUse, // red
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 14.0,
                                  minHeight: 14.0,
                                ),
                                child: const Text(
                                  '2',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(width: 8.0),
                        // Avatar rounded
                        Container(
                          width: 32.0,
                          height: 32.0,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(color: AppColors.border, width: 1.0),
                            image: const DecorationImage(
                              image: NetworkImage(
                                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=100&q=80',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Content Body
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 96.0),
                sliver: BlocBuilder<DashboardBloc, DashboardState>(
                  builder: (context, state) {
                    if (state is DashboardLoading ||
                        state is DashboardInitial) {
                      return _buildLoadingSkeleton();
                    } else if (state is DashboardLoaded) {
                      return _buildDashboardContent(
                          state.stats, crossAxisCount, childAspectRatio, displayName);
                    } else if (state is DashboardError) {
                      return _buildErrorState(state.message);
                    }
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SliverList(
      delegate: SliverChildListDelegate([
        // 1. Greeting header skeleton
        Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceLight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 180.0, height: 26.0, color: Colors.white),
              const SizedBox(height: 8.0),
              Container(width: 120.0, height: 16.0, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 24.0),

        // 2. Carousel car placeholder
        Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceLight,
          child: Container(
            height: 140.0,
            margin: const EdgeInsets.symmetric(horizontal: 32.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
          ),
        ),
        const SizedBox(height: 12.0),

        // 3. Dots indicator placeholder
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) => Container(
            width: index == 0 ? 16.0 : 6.0,
            height: 6.0,
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(3.0),
            ),
          )),
        ),
        const SizedBox(height: 24.0),

        // 4. Stats cards grid skeleton (row of battery and odometer/climate)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Card: Battery Cylinder Shimmer
            Expanded(
              child: Shimmer.fromColors(
                baseColor: AppColors.surface,
                highlightColor: AppColors.surfaceLight,
                child: Container(
                  height: 196.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            // Right Column: Odometer & Climate Shimmers
            Expanded(
              child: Column(
                children: [
                  Shimmer.fromColors(
                    baseColor: AppColors.surface,
                    highlightColor: AppColors.surfaceLight,
                    child: Container(
                      height: 92.0,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  Shimmer.fromColors(
                    baseColor: AppColors.surface,
                    highlightColor: AppColors.surfaceLight,
                    child: Container(
                      height: 92.0,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16.0),

        // 5. Charging station card shimmer
        Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceLight,
          child: Container(
            height: 110.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
          ),
        ),
        const SizedBox(height: 28.0),

        // 6. Section header & Activity Line Chart Shimmer
        Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceLight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 160.0, height: 18.0, color: Colors.white),
              const SizedBox(height: 12.0),
              Container(
                height: 200.0,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.0),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildDashboardContent(
    DashboardStats stats,
    int crossAxisCount,
    double childAspectRatio,
    String displayName,
  ) {
    // Dynamic greeting based on time of day
    final int hour = DateTime.now().hour;
    String greetingPrefix = 'Good Morning';
    if (hour >= 12 && hour < 17) {
      greetingPrefix = 'Good Afternoon';
    } else if (hour >= 17 && hour < 22) {
      greetingPrefix = 'Good Evening';
    } else if (hour >= 22 || hour < 5) {
      greetingPrefix = 'Good Night';
    }

    final activeCar = _vehicles[_activeCarIndex];

    return SliverList(
      delegate: SliverChildListDelegate([
        // A. GREETING HEADER
        Text(
          '$greetingPrefix,\n$displayName!',
          style: AppTextStyles.displayLarge.copyWith(
            fontSize: 28.0,
            fontWeight: FontWeight.bold,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          activeCar['name'] as String,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16.0),

        // B. CAR SLIDER (PAGEVIEW CAROUSEL)
        SizedBox(
          height: 160.0,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _vehicles.length,
            onPageChanged: (index) {
              setState(() {
                _activeCarIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final car = _vehicles[index];
              final String img = car['image'] as String;
              final Color glowColor = _activeCarIndex == 0
                  ? Colors.blueAccent
                  : (_activeCarIndex == 1 ? AppColors.accent : Colors.orangeAccent);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Glow background behind the car
                  Container(
                    width: 260.0,
                    height: 110.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(100.0),
                      gradient: RadialGradient(
                        colors: [
                          glowColor.withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                        radius: 0.5,
                      ),
                    ),
                  ),
                  // Image
                  Image.asset(
                    img,
                    height: 140.0,
                    fit: BoxFit.contain,
                  ),
                ],
              );
            },
          ),
        ),

        // Page indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_vehicles.length, (index) {
            final bool isActive = _activeCarIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              height: 6.0,
              width: isActive ? 16.0 : 6.0,
              decoration: BoxDecoration(
                color: isActive ? AppColors.accent : AppColors.border,
                borderRadius: BorderRadius.circular(3.0),
              ),
            );
          }),
        ),
        const SizedBox(height: 20.0),

        // C. STATS GRID (Battery on left, Distance & Climate on right)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Card: Battery cylinder Card
            Expanded(
              child: VehicleBatteryCard(
                percentage: activeCar['battery'] as int,
                rangeText: activeCar['range'] as String,
                lastCharged: activeCar['lastCharged'] as String,
                statusText: activeCar['status'] as String,
                powerText: activeCar['power'] as String,
              ),
            ),
            const SizedBox(width: 12.0),
            // Right Cards: Stack of Odometer and Climate
            Expanded(
              child: Column(
                children: [
                  VehicleOdometerCard(
                    value: activeCar['distance'] as String,
                    label: 'Total Distance',
                  ),
                  const SizedBox(height: 12.0),
                  VehicleClimateCard(
                    value: activeCar['climate'] as String,
                    label: activeCar['weather'] as String,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16.0),

        // D. CHARGING STATION CARD
        ChargingStationCard(
          onTap: () => context.go('/map'),
        ),
        const SizedBox(height: 28.0),

        // E. Section: Fleet Activity Line Chart
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Fleet Activity — Last 7 Days',
                style: AppTextStyles.headingMedium),
            IconButton(
              icon: const Icon(Icons.info_outline,
                  size: 18.0, color: AppColors.textMuted),
              onPressed: () {},
            )
          ],
        ),
        const SizedBox(height: 10.0),
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: ActivityLineChart(data: stats.weeklyActivity),
        ),
        const SizedBox(height: 28.0),

        // F. Section: Battery Distribution Bar Chart
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Battery Distribution', style: AppTextStyles.headingMedium),
            IconButton(
              icon: const Icon(Icons.bar_chart,
                  size: 18.0, color: AppColors.textMuted),
              onPressed: () {},
            )
          ],
        ),
        const SizedBox(height: 10.0),
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.border, width: 1.0),
          ),
          child: BatteryBarChart(distribution: stats.batteryDistribution),
        ),
        const SizedBox(height: 32.0),

        // G. Section: Quick Operations
        Text('Quick Operations', style: AppTextStyles.headingMedium),
        const SizedBox(height: 12.0),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.map_outlined,
                title: 'Track Live',
                subtitle: 'Open telemetry map',
                color: AppColors.accent,
                onTap: () => context.go('/map'),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.electric_car_outlined,
                title: 'Manage Fleet',
                subtitle: 'View active vehicles',
                color: Colors.blueAccent,
                onTap: () => context.go('/fleet'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
      ]),
    );
  }

  Widget _buildErrorState(String message) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.0),
          border:
              Border.all(color: AppColors.statusInUse.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline,
                size: 48.0, color: AppColors.statusInUse),
            const SizedBox(height: 16.0),
            Text(
              'Failed to load stats',
              style: AppTextStyles.headingMedium
                  .copyWith(color: AppColors.statusInUse),
            ),
            const SizedBox(height: 8.0),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 16.0),
            ElevatedButton.icon(
              onPressed: () => _dashboardBloc.add(const LoadDashboard()),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            )
          ],
        ),
      ),
    );
  }

}

class _QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _isPressed ? 0.96 : (_isHovered ? 1.03 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() {
          _isPressed = false;
          widget.onTap();
        }),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: _isHovered ? widget.color : AppColors.border,
                width: _isHovered ? 1.5 : 1.0,
              ),
              boxShadow: [
                if (_isHovered)
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.08),
                    blurRadius: 12.0,
                    spreadRadius: 1.0,
                  )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 18.0),
                ),
                const SizedBox(height: 10.0),
                Text(
                  widget.title,
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0,
                  ),
                ),
                const SizedBox(height: 1.0),
                Text(
                  widget.subtitle,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 10.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PulsingStatusDot extends StatefulWidget {
  const PulsingStatusDot({super.key});

  @override
  State<PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<PulsingStatusDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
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
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.statusAvailable,
            boxShadow: [
              BoxShadow(
                color: AppColors.statusAvailable.withValues(
                  alpha: 0.2 + (_animation.value * 0.6),
                ),
                blurRadius: 3 + (_animation.value * 5),
                spreadRadius: _animation.value * 1.5,
              )
            ],
          ),
        );
      },
    );
  }
}
