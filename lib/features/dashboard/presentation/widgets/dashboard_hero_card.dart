import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class DashboardHeroCard extends StatefulWidget {
  final int totalFleet;
  final int totalAvailable;

  const DashboardHeroCard({
    required this.totalFleet,
    required this.totalAvailable,
    super.key,
  });

  @override
  State<DashboardHeroCard> createState() => _DashboardHeroCardState();
}

class _DashboardHeroCardState extends State<DashboardHeroCard>
    with SingleTickerProviderStateMixin {
  int _activeIndex = 0;
  late final AnimationController _glowController;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'People Mover',
      'image': 'assets/images/people_mover.webp',
      'count': 8,
      'available': 6,
      'availability': '75%',
      'ratio': 0.75,
      'color': Colors.blueAccent,
    },
    {
      'name': 'Mini Cart',
      'image': 'assets/images/mini_cart.webp',
      'count': 7,
      'available': 4,
      'availability': '57%',
      'ratio': 0.57,
      'color': AppColors.accent,
    },
    {
      'name': 'Mini Buses',
      'image': 'assets/images/mini_buses.webp',
      'count': 5,
      'available': 2,
      'availability': '40%',
      'ratio': 0.40,
      'color': Colors.orangeAccent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 360;
    
    final active = _categories[_activeIndex];
    final String imagePath = active['image'] as String;
    final String categoryName = active['name'] as String;
    final int count = active['count'] as int;
    final int available = active['available'] as int;
    final String availability = active['availability'] as String;
    final double ratio = active['ratio'] as double;
    final Color activeColor = active['color'] as Color;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surface,
            const Color(0xFF0F1B35).withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Column(
        children: [
          // 1. Sleek Segmented Capsule Track for Category Switcher
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.all(3.0),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBg.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(_categories.length, (index) {
                  final cat = _categories[index];
                  final bool isSelected = _activeIndex == index;
                  final Color activeColor = cat['color'] as Color;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 10.0 : 14.0,
                        vertical: 6.0,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? activeColor.withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.0),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: activeColor.withValues(alpha: 0.1),
                              blurRadius: 4.0,
                              spreadRadius: 0.5,
                            )
                        ],
                      ),
                      child: Text(
                        cat['name'] as String,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isSelected ? activeColor : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: isSmallScreen ? 9.5 : 11.0,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16.0),

          // 2. Main Hero Contents (Left Stats, Right Image)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left side: Stats Details
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Fleet',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: isSmallScreen ? 10.0 : 12.0,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$count',
                          style: AppTextStyles.displayMedium.copyWith(
                            fontSize: isSmallScreen ? 34.0 : 42.0,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'Units',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: isSmallScreen ? 12.0 : 14.0,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      categoryName,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: activeColor,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    
                    // Horizontal thin divider
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        height: 1.0,
                        color: AppColors.border.withValues(alpha: 0.5),
                      ),
                    ),

                    Text(
                      'Category Availability',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontSize: isSmallScreen ? 9.0 : 11.0,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      availability,
                      style: AppTextStyles.headingLarge.copyWith(
                        color: AppColors.statusAvailable,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 20.0 : 24.0,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    
                    // Green Progress Bar
                    Container(
                      height: 5.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(3.0),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.statusAvailable,
                            borderRadius: BorderRadius.circular(3.0),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.statusAvailable.withValues(alpha: 0.4),
                                blurRadius: 4.0,
                                spreadRadius: 0.5,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),

                    // Available Count Subtext
                    Row(
                      children: [
                        Container(
                          width: 6.0,
                          height: 6.0,
                          decoration: const BoxDecoration(
                            color: AppColors.statusAvailable,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          '$available Active / Ready',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: isSmallScreen ? 9.0 : 11.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8.0),

              // Right side: Image showcase container with green radial glow
              Expanded(
                flex: 5,
                child: AspectRatio(
                  aspectRatio: 1.4,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Radial pulsing glow background matching category accent color
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) {
                          final double pulse = _glowController.value;
                          return Container(
                            width: 125.0 + (pulse * 30.0),
                            height: 125.0 + (pulse * 30.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  activeColor.withValues(
                                    alpha: 0.14 + (pulse * 0.08),
                                  ),
                                  activeColor.withValues(alpha: 0.02),
                                  Colors.transparent,
                                ],
                                radius: 0.5,
                              ),
                            ),
                          );
                        },
                      ),
                      
                      // Animated Swapping Image
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.08, 0.0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              )),
                              child: child,
                            ),
                          );
                        },
                        child: Image.asset(
                          imagePath,
                          key: ValueKey<String>(imagePath),
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
