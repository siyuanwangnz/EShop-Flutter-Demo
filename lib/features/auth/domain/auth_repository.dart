import 'package:eshop_flutter_demo/features/auth/domain/user.dart';

abstract interface class AuthRepository {
  Future<User?> restoreSession();
  Future<User> login({required String email, required String password});
  Future<User> register({
    required String name,
    required String email,
    required String password,
  });
  Future<User> updateProfile({
    required String name,
    required String email,
    String? password,
  });
  Future<void> logout();
}
