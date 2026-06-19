import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class FilterChipsRow extends StatelessWidget {
  final String activeFilter;
  final void Function(String) onFilterChanged;

  const FilterChipsRow({
    required this.activeFilter,
    required this.onFilterChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const List<Map<String, String>> filters = [
      {'key': 'all', 'label': 'All'},
      {'key': 'available', 'label': 'Available'},
      {'key': 'in_use', 'label': 'In Use'},
      {'key': 'charging', 'label': 'Charging'},
      {'key': 'offline', 'label': 'Offline'},
    ];

    return SizedBox(
      height: 38.0,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        separatorBuilder: (context, index) => const SizedBox(width: 8.0),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final bool isSelected = activeFilter == filter['key'];
          final Color accentColor = _getFilterColor(filter['key']!);

          return GestureDetector(
            onTap: () => onFilterChanged(filter['key']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withValues(alpha: 0.12)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: isSelected ? accentColor : AppColors.border,
                  width: 1.0,
                ),
              ),
              child: Center(
                child: Text(
                  filter['label']!,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: isSelected ? accentColor : AppColors.textSecondary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getFilterColor(String filterKey) {
    switch (filterKey) {
      case 'available':
        return AppColors.statusAvailable;
      case 'in_use':
        return AppColors.statusInUse;
      case 'charging':
        return AppColors.statusCharging;
      case 'offline':
        return AppColors.statusOffline;
      case 'all':
      default:
        return AppColors.accent;
    }
  }
}
