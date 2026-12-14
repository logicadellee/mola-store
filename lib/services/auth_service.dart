import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

class AuthService {
  // REGISTER
  static Future<dynamic> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    return ApiService.post('/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  // LOGIN
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post('/login', {
      'email': email,
      'password': password,
    });

    final token = response['data']?['token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Token login tidak ditemukan');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token.toString());

    return response;
  }

  // LOGOUT
  static Future<dynamic> logout() async {
    try {
      final response = await ApiService.post('/logout', {}, withToken: true);

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');

      return response;
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');

      rethrow;
    }
  }

  // CEK STATUS LOGIN
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return token != null && token.isNotEmpty;
  }
}
