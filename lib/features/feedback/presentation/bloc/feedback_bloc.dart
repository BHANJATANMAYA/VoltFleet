import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/trip_feedback.dart';
import '../../domain/repositories/feedback_repository.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final FeedbackRepository repository;
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  FeedbackBloc({required this.repository}) : super(const FeedbackInitial()) {
    on<InitFeedback>(_onInitFeedback);
    on<UpdateStarRating>(_onUpdateStarRating);
    on<ToggleCategory>(_onToggleCategory);
    on<UpdateComment>(_onUpdateComment);
    on<SubmitFeedback>(_onSubmitFeedback);
  }

  void _onInitFeedback(
    InitFeedback event,
    Emitter<FeedbackState> emit,
  ) {
    emit(FeedbackEditing(
      vehicleId: event.vehicleId,
      stars: 0,
      selectedCategories: const [],
      comment: '',
    ));
  }

  void _onUpdateStarRating(
    UpdateStarRating event,
    Emitter<FeedbackState> emit,
  ) {
    if (state is FeedbackEditing) {
      final s = state as FeedbackEditing;
      emit(s.copyWith(stars: event.stars));
    }
  }

  void _onToggleCategory(
    ToggleCategory event,
    Emitter<FeedbackState> emit,
  ) {
    if (state is FeedbackEditing) {
      final s = state as FeedbackEditing;
      final List<String> updatedCategories = List.from(s.selectedCategories);
      if (updatedCategories.contains(event.category)) {
        updatedCategories.remove(event.category);
      } else {
        updatedCategories.add(event.category);
      }
      emit(s.copyWith(selectedCategories: updatedCategories));
    }
  }

  void _onUpdateComment(
    UpdateComment event,
    Emitter<FeedbackState> emit,
  ) {
    if (state is FeedbackEditing) {
      final s = state as FeedbackEditing;
      emit(s.copyWith(comment: event.comment));
    }
  }

  Future<void> _onSubmitFeedback(
    SubmitFeedback event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state is FeedbackEditing) {
      final s = state as FeedbackEditing;
      
      if (s.stars <= 0) {
        emit(const FeedbackError(message: 'Please rate your trip with at least 1 star.'));
        return;
      }

      emit(s.copyWith(isSubmitting: true));

      // Fetch active user UUID, fallback to mock if unauthenticated
      final String userId = _supabaseClient.auth.currentUser?.id ?? '00000000-0000-0000-0000-000000000000';

      final feedback = TripFeedback(
        vehicleId: s.vehicleId,
        userId: userId,
        stars: s.stars,
        comment: s.comment,
        categories: s.selectedCategories,
        createdAt: DateTime.now(),
      );

      final result = await repository.submitFeedback(feedback);

      result.fold(
        (failure) => emit(FeedbackError(message: failure.message)),
        (_) => emit(const FeedbackSubmitted()),
      );
    }
  }
}
