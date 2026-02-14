import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../config/constants.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<User> login(String email, String password) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final data = response.data;
    await _storage.write(key: AppConstants.authTokenKey, value: data['token']);
    await _storage.write(key: AppConstants.userIdKey, value: data['user']['id']);
    await _storage.write(key: AppConstants.userEmailKey, value: data['user']['email']);

    return User.fromJson(data['user']);
  }

  Future<User> register(String email, String password, String firstName, String lastName) async {
    final response = await _apiService.post(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      },
    );

    final data = response.data;
    await _storage.write(key: AppConstants.authTokenKey, value: data['token']);
    await _storage.write(key: AppConstants.userIdKey, value: data['user']['id']);
    await _storage.write(key: AppConstants.userEmailKey, value: data['user']['email']);

    return User.fromJson(data['user']);
  }

  Future<User?> getCurrentUser() async {
    final token = await _storage.read(key: AppConstants.authTokenKey);
    if (token == null) return null;

    try {
      final response = await _apiService.get('/auth/me');
      return User.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}
