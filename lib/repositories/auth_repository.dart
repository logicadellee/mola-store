import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AuthRepository {
  final ProfileService _profileService;

  AuthRepository({ProfileService? profileService})
    : _profileService = profileService ?? ProfileService();

  Future<dynamic> login({required String email, required String password}) {
    return AuthService.login(email: email, password: password);
  }

  Future<dynamic> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) {
    return AuthService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  Future<dynamic> logout() {
    return AuthService.logout();
  }

  Future<bool> hasToken() {
    return AuthService.isLoggedIn();
  }

  Future<bool> validateSession() async {
    if (!await hasToken()) {
      return false;
    }

    await _profileService.getProfile().timeout(const Duration(seconds: 15));

    return true;
  }
}
