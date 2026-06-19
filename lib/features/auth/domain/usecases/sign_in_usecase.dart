import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;

  const SignInUseCase({required this.repository});

  Future<Either<Failure, String>> call(String email, String password) async {
    if (email.trim().isEmpty) {
      return const Left(AuthFailure('Email cannot be empty.'));
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return const Left(AuthFailure('Please enter a valid email address.'));
    }
    if (password.length < 6) {
      return const Left(AuthFailure('Password must be at least 6 characters.'));
    }

    return repository.signIn(email: email, password: password);
  }
}
