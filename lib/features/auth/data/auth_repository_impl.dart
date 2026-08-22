import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eshop_flutter_demo/core/error/app_exception.dart';
import 'package:eshop_flutter_demo/core/storage/secure_storage_service.dart';
import 'package:eshop_flutter_demo/features/auth/domain/auth_repository.dart';
import 'package:eshop_flutter_demo/features/auth/domain/user.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dio, this._storage);

  final Dio _dio;
  final SecureStorageService _storage;

  @override
  Future<User?> restoreSession() async {
    final token = await _storage.read(StorageKeys.accessToken);
    final userJson = await _storage.read(StorageKeys.user);
    if (token == null || userJson == null) return null;
    try {
      return _parseUser(jsonDecode(userJson) as Map<String, dynamic>);
    } on Object {
      await logout();
      return null;
    }
  }

  @override
  Future<User> login({required String email, required String password}) =>
      _authenticate('/api/users/login', {'email': email, 'password': password});

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) => _authenticate('/api/users', {
    'name': name,
    'email': email,
    'password': password,
  });

  @override
  Future<User> updateProfile({
    required String name,
    required String email,
    String? password,
  }) async {
    try {
      final body = <String, dynamic>{'name': name, 'email': email};
      if (password != null && password.isNotEmpty) body['password'] = password;
      final response = await _dio.put<Map<String, dynamic>>(
        '/api/users/profile',
        data: body,
      );
      return _saveSession(response.data!);
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }

  Future<User> _authenticate(String path, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return _saveSession(response.data!);
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }

  Future<User> _saveSession(Map<String, dynamic> json) async {
    final token = json['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const AppException('The server returned an invalid session.');
    }
    final user = _parseUser(json);
    await Future.wait([
      _storage.write(StorageKeys.accessToken, token),
      _storage.write(StorageKeys.user, jsonEncode(_userToJson(user))),
    ]);
    return user;
  }

  User _parseUser(Map<String, dynamic> json) => User(
    id: (json['_id'] ?? json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    isAdmin: json['isAdmin'] == true,
  );

  Map<String, dynamic> _userToJson(User user) => {
    '_id': user.id,
    'name': user.name,
    'email': user.email,
    'isAdmin': user.isAdmin,
  };

  @override
  Future<void> logout() async {
    await Future.wait([
      _storage.delete(StorageKeys.accessToken),
      _storage.delete(StorageKeys.user),
    ]);
  }
}
