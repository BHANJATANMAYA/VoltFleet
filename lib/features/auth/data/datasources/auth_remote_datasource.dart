import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';

abstract class AuthRemoteDataSource {
  Future<String> signIn({required String email, required String password});
  Future<void> signOut();
  bool get isAuthenticated;
  String? get currentUserName;
  String? get currentUserEmail;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient client;

  AuthRemoteDataSourceImpl({required this.client});

  @override
  Future<String> signIn({required String email, required String password}) async {
    try {
      final AuthResponse response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final User? user = response.user;
      if (user == null) {
        throw const AppException('Login failed: User data not found.');
      }

      // Check if user has display name metadata or fallback to email prefix
      final String? name = user.userMetadata?['display_name'] as String?;
      if (name != null && name.isNotEmpty) {
        return name;
      }
      return email.split('@')[0];
    } on AuthException catch (e) {
      throw AppException(e.message);
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } on AuthException catch (e) {
      throw AppException(e.message);
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  @override
  bool get isAuthenticated => client.auth.currentUser != null;

  @override
  String? get currentUserName {
    final user = client.auth.currentUser;
    if (user == null) return null;
    final String? name = user.userMetadata?['display_name'] as String?;
    if (name != null && name.isNotEmpty) return name;
    return user.email?.split('@')[0];
  }

  @override
  String? get currentUserEmail => client.auth.currentUser?.email;
}
