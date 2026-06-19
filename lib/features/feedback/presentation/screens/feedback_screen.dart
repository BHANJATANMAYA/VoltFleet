import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import '../widgets/star_rating_widget.dart';
import '../../../fleet/presentation/bloc/fleet_bloc.dart';
import '../../../fleet/presentation/bloc/fleet_event.dart';

class FeedbackScreen extends StatefulWidget {
  final String? vehicleId;

  const FeedbackScreen({
    super.key,
    this.vehicleId,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  late final FeedbackBloc _feedbackBloc;
  final TextEditingController _commentController = TextEditingController();

  // Categories list for checkboxes
  final List<String> _categories = const [
    'Comfort',
    'Battery Life',
    'Cleanliness',
    'Navigation',
    'Vehicle Speed',
    'AC / Cabin Temp',
  ];

  @override
  void initState() {
    super.initState();
    _feedbackBloc = getIt<FeedbackBloc>();

    // Resolve vehicle id from extra parameters if null
    final String resolvedId = widget.vehicleId ?? 'mock-uuid-1';
    _feedbackBloc.add(InitFeedback(vehicleId: resolvedId));
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitFeedback() {
    _feedbackBloc.add(const SubmitFeedback());
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Poor 😞';
      case 2:
        return 'Fair 😐';
      case 3:
        return 'Good 🙂';
      case 4:
        return 'Great 😃';
      case 5:
        return 'Excellent! ⚡';
      default:
        return 'Tap stars to rate your trip';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FeedbackBloc>(
      create: (_) => _feedbackBloc,
      child: BlocConsumer<FeedbackBloc, FeedbackState>(
        listener: (context, state) {
          if (state is FeedbackSubmitted) {
            // Optimistic update vehicle status to available when trip ends
            final String resolvedId = widget.vehicleId ?? 'mock-uuid-1';
            getIt<FleetBloc>().add(
              UpdateVehicleStatus(
                vehicleUuid: resolvedId,
                status: AppConstants.statusAvailable,
              ),
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thank you! Feedback submitted successfully.'),
                backgroundColor: AppColors.statusAvailable,
              ),
            );

            // Pop back to vehicles detail screen or directory
            context.go(AppConstants.routeFleet);
          } else if (state is FeedbackError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.statusInUse,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is FeedbackEditing) {
            final int stars = state.stars;
            final bool isSubmitting = state.isSubmitting;

            return Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              appBar: AppBar(
                title: Text('Trip Feedback', style: AppTextStyles.displaySmall),
                backgroundColor: AppColors.surface,
                elevation: 0,
                shape: const Border(
                  bottom: BorderSide(color: AppColors.border, width: 1.0),
                ),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 100.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // SECTION A: Header card
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.electric_car,
                              color: AppColors.accent,
                              size: 36.0,
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Text(
                            'How was your trip?',
                            style: AppTextStyles.displayMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            'Your review helps us keep the fleet running efficiently.',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textMuted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // SECTION B: Vehicle summary
                    Text('Trip Summary', style: AppTextStyles.headingMedium),
                    const SizedBox(height: 10.0),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                              child: _buildSummaryItem(
                                  Icons.timer_outlined, 'Duration', '45 mins')),
                          Expanded(
                              child: _buildSummaryItem(
                                  Icons.map_outlined, 'Distance', '23.4 km')),
                          Expanded(
                              child: _buildSummaryItem(Icons.bolt_outlined,
                                  'Energy Used', '4.2 kWh')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // SECTION C: Star Rating Widget
                    Text('Rating', style: AppTextStyles.headingMedium),
                    const SizedBox(height: 12.0),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24.0),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: Column(
                        children: [
                          StarRatingWidget(
                            rating: stars,
                            onRatingChanged: (val) {
                              _feedbackBloc.add(UpdateStarRating(stars: val));
                            },
                          ),
                          const SizedBox(height: 12.0),
                          Text(
                            _getRatingText(stars),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: stars > 0
                                  ? AppColors.accent
                                  : AppColors.textMuted,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // SECTION D: Category checkbox chips
                    Text('What went well?', style: AppTextStyles.headingMedium),
                    const SizedBox(height: 12.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: _categories.map((category) {
                        final bool isSelected =
                            state.selectedCategories.contains(category);
                        return ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (_) {
                            _feedbackBloc
                                .add(ToggleCategory(category: category));
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24.0),

                    // SECTION E: Comment field
                    Text('Comments (Optional)',
                        style: AppTextStyles.headingMedium),
                    const SizedBox(height: 10.0),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: AppColors.border, width: 1.0),
                      ),
                      child: TextField(
                        controller: _commentController,
                        onChanged: (val) {
                          _feedbackBloc.add(UpdateComment(comment: val));
                        },
                        style: AppTextStyles.bodyLarge,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Tell us about your trip experience...',
                          hintStyle: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textMuted),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.all(16.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32.0),

                    // SECTION F: Submit button
                    SizedBox(
                      height: 56.0,
                      child: ElevatedButton(
                        onPressed: (stars == 0 || isSubmitting)
                            ? null
                            : _submitFeedback,
                        child: isSubmitting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.scaffoldBg,
                                ),
                              )
                            : Text(
                                'Submit Feedback',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.scaffoldBg,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40.0),
                  ],
                ),
              ),
            );
          }
          return const Scaffold(
            backgroundColor: AppColors.scaffoldBg,
            body: Center(
                child: CircularProgressIndicator(color: AppColors.accent)),
          );
        },
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.textMuted, size: 20.0),
        const SizedBox(height: 6.0),
        Text(value,
            style: AppTextStyles.labelMedium
                .copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2.0),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}
