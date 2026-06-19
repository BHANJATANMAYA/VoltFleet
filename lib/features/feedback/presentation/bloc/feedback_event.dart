import 'package:equatable/equatable.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

class InitFeedback extends FeedbackEvent {
  final String vehicleId;

  const InitFeedback({required this.vehicleId});

  @override
  List<Object?> get props => [vehicleId];
}

class UpdateStarRating extends FeedbackEvent {
  final int stars;

  const UpdateStarRating({required this.stars});

  @override
  List<Object?> get props => [stars];
}

class ToggleCategory extends FeedbackEvent {
  final String category;

  const ToggleCategory({required this.category});

  @override
  List<Object?> get props => [category];
}

class UpdateComment extends FeedbackEvent {
  final String comment;

  const UpdateComment({required this.comment});

  @override
  List<Object?> get props => [comment];
}

class SubmitFeedback extends FeedbackEvent {
  const SubmitFeedback();
}
