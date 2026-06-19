// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************
//
// Hand-written shim — run `dart run build_runner build --delete-conflicting-outputs`
// to regenerate from the @JsonSerializable annotation on FeedbackModel.

part of 'feedback_model.dart';

FeedbackModel _$FeedbackModelFromJson(Map<String, dynamic> json) =>
    FeedbackModel(
      id: json['id'] as String?,
      vehicleId: json['vehicle_id'] as String,
      userId: json['user_id'] as String,
      stars: (json['stars'] as num).toInt(),
      comment: json['comment'] as String? ?? '',
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FeedbackModelToJson(FeedbackModel instance) {
  final val = <String, dynamic>{};

  void writeNotNull(String key, dynamic value) {
    if (value != null) {
      val[key] = value;
    }
  }

  writeNotNull('id', instance.id);
  val['vehicle_id'] = instance.vehicleId;
  val['user_id'] = instance.userId;
  val['stars'] = instance.stars;
  val['comment'] = instance.comment;
  val['categories'] = instance.categories;
  writeNotNull('created_at', instance.createdAt?.toIso8601String());
  return val;
}
