<<<<<<< HEAD

import 'package:shared_preferences/shared_preferences.dart';
=======
import 'package:shared_preferences/shared_preferences.dart';

>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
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
    return await ApiService.post('/register', {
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

    final token = response['data']['token'];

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
<<<<<<< HEAD
      final response = await ApiService.post(
        '/logout',
        {},
        withToken: true,
      );
=======
      final response = await ApiService.post('/logout', {}, withToken: true);
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62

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
    return prefs.getString('token') != null;
  }
<<<<<<< HEAD
}
=======
}
>>>>>>> 1a2d9f208b2c78ca2ce97b8a9a6db59945973a62
