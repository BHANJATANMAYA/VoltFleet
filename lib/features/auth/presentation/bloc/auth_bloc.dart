import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signInUseCase;
  final AuthRepository authRepository;

  AuthBloc({
    required this.signInUseCase,
    required this.authRepository,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignInRequested>(_onAuthSignInRequested);
    on<AuthSignOutRequested>(_onAuthSignOutRequested);
    on<AuthDemoModeRequested>(_onAuthDemoModeRequested);
  }

  void _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) {
    if (authRepository.isAuthenticated) {
      final name = authRepository.currentUserName ?? 'Fleet Admin';
      emit(AuthAuthenticated(userName: name));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onAuthSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await signInUseCase(event.email, event.password);
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (userName) => emit(AuthAuthenticated(userName: userName)),
    );
  }

  Future<void> _onAuthSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await authRepository.signOut();
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }

  void _onAuthDemoModeRequested(
    AuthDemoModeRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthLoading());
    // Direct bypass to showcase dashboard features without configuring Supabase connection
    emit(const AuthAuthenticated(userName: 'Demo Admin ⚡'));
  }
}
