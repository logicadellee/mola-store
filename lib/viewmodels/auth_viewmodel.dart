import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;

  void _startLoading() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _stopLoading() {
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    if (_isLoading) return false;

    _startLoading();

    try {
      await _repository.login(email: email, password: password);

      _isLoggedIn = true;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _stopLoading();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (_isLoading) return false;

    _startLoading();

    try {
      await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _stopLoading();
    }
  }

  Future<bool> logout() async {
    if (_isLoading) return false;

    _startLoading();

    try {
      await _repository.logout();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isLoggedIn = false;
      _stopLoading();
    }
  }

  Future<bool> checkSession() async {
    if (_isLoading) return false;

    _startLoading();

    try {
      _isLoggedIn = await _repository.validateSession();

      return _isLoggedIn;
    } catch (e) {
      _isLoggedIn = false;
      _errorMessage = e.toString();

      return false;
    } finally {
      _stopLoading();
    }
  }
}
