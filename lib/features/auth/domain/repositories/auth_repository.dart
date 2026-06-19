import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, String>> signIn({
    required String email,
    required String password,
  });
  Future<Either<Failure, void>> signOut();
  bool get isAuthenticated;
  String? get currentUserName;
  String? get currentUserEmail;
}
