import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/trip_feedback.dart';

abstract class FeedbackRepository {
  Future<Either<Failure, void>> submitFeedback(TripFeedback feedback);
}
