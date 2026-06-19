import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StatCard extends StatefulWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accentColor;
  final bool isHighlighted;
  final String? trend;
  final bool? isTrendPositive;

  const StatCard({
    required this.icon,
    required this.value,
    required this.label,
    super.key,
    this.accentColor = AppColors.accent,
    this.isHighlighted = false,
    this.trend,
    this.isTrendPositive,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final Color strokeColor = _isHovered
        ? widget.accentColor
        : (widget.isHighlighted
            ? widget.accentColor.withValues(alpha: 0.5)
            : AppColors.border);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isHovered = true),
        onTapUp: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: strokeColor,
              width: _isHovered || widget.isHighlighted ? 1.5 : 1.0,
            ),
            boxShadow: [
              if (_isHovered || widget.isHighlighted)
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.08),
                  blurRadius: 12.0,
                  spreadRadius: 2.0,
                )
            ],
          ),
          child: LayoutBuilder(builder: (context, constraints) {
            final double height = constraints.maxHeight;

            // Dynamically adjust spacing based on height constraints
            final double topSpacing = height > 100 ? 10.0 : 4.0;
            final double iconSize = height > 100 ? 20.0 : 16.0;
            final double iconPadding = height > 100 ? 8.0 : 4.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.all(iconPadding),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.accentColor,
                        size: iconSize,
                      ),
                    ),
                    if (widget.trend != null && height > 80)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5.0, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: widget.isTrendPositive == true
                              ? AppColors.statusAvailable
                                  .withValues(alpha: 0.12)
                              : AppColors.statusInUse.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.isTrendPositive == true
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: widget.isTrendPositive == true
                                  ? AppColors.statusAvailable
                                  : AppColors.statusInUse,
                              size: 8.0,
                            ),
                            const SizedBox(width: 1.0),
                            Text(
                              widget.trend!,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: widget.isTrendPositive == true
                                    ? AppColors.statusAvailable
                                    : AppColors.statusInUse,
                                fontSize: 8.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(height: topSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.value,
                            style: AppTextStyles.statNumber.copyWith(
                              color: widget.isHighlighted
                                  ? widget.accentColor
                                  : AppColors.textPrimary,
                              fontSize: height > 100 ? 32.0 : 24.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textMuted,
                          fontSize: height > 100 ? 13.0 : 11.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
