import '../../domain/entities/trip_feedback.dart';

class FeedbackModel extends TripFeedback {
  const FeedbackModel({
    required super.vehicleId, required super.userId, required super.stars, required super.comment, required super.categories, super.id,
    super.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'] as String?,
      vehicleId: json['vehicle_id'] as String,
      userId: json['user_id'] as String,
      stars: (json['stars'] as num).toInt(),
      comment: json['comment'] as String? ?? '',
      categories: List<String>.from(json['categories'] as List<dynamic>? ?? []),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'vehicle_id': vehicleId,
      'user_id': userId,
      'stars': stars,
      'comment': comment,
      'categories': categories,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  factory FeedbackModel.fromEntity(TripFeedback feedback) {
    return FeedbackModel(
      id: feedback.id,
      vehicleId: feedback.vehicleId,
      userId: feedback.userId,
      stars: feedback.stars,
      comment: feedback.comment,
      categories: feedback.categories,
      createdAt: feedback.createdAt,
    );
  }
}
