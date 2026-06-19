import 'package:equatable/equatable.dart';

abstract class FeedbackState extends Equatable {
  const FeedbackState();

  @override
  List<Object?> get props => [];
}

class FeedbackInitial extends FeedbackState {
  const FeedbackInitial();
}

class FeedbackEditing extends FeedbackState {
  final String vehicleId;
  final int stars;
  final List<String> selectedCategories;
  final String comment;
  final bool isSubmitting;

  const FeedbackEditing({
    required this.vehicleId,
    required this.stars,
    required this.selectedCategories,
    required this.comment,
    this.isSubmitting = false,
  });

  FeedbackEditing copyWith({
    String? vehicleId,
    int? stars,
    List<String>? selectedCategories,
    String? comment,
    bool? isSubmitting,
  }) {
    return FeedbackEditing(
      vehicleId: vehicleId ?? this.vehicleId,
      stars: stars ?? this.stars,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      comment: comment ?? this.comment,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        vehicleId,
        stars,
        selectedCategories,
        comment,
        isSubmitting,
      ];
}

class FeedbackSubmitted extends FeedbackState {
  const FeedbackSubmitted();
}

class FeedbackError extends FeedbackState {
  final String message;

  const FeedbackError({required this.message});

  @override
  List<Object?> get props => [message];
}
