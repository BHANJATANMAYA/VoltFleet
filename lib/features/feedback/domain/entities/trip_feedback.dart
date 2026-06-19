import 'package:equatable/equatable.dart';

class TripFeedback extends Equatable {
  final String? id;
  final String vehicleId;
  final String userId;
  final int stars;
  final String comment;
  final List<String> categories;
  final DateTime? createdAt;

  const TripFeedback({
    required this.vehicleId, required this.userId, required this.stars, required this.comment, required this.categories, this.id,
    this.createdAt,
  });

  TripFeedback copyWith({
    String? id,
    String? vehicleId,
    String? userId,
    int? stars,
    String? comment,
    List<String>? categories,
    DateTime? createdAt,
  }) {
    return TripFeedback(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      userId: userId ?? this.userId,
      stars: stars ?? this.stars,
      comment: comment ?? this.comment,
      categories: categories ?? this.categories,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        userId,
        stars,
        comment,
        categories,
        createdAt,
      ];
}
