import 'package:flutter/foundation.dart';
import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/features/auth/data/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository) : _email = _repository.savedSession();

  final AuthRepository _repository;
  String? _email;
  bool _isLoading = false;
  String? _error;

  bool get isLoggedIn => _email != null;
  String? get email => _email;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> login(
    String email,
    String password, {
    required bool remember,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.login(
        email: email,
        password: password,
        remember: remember,
      );
      _email = email.trim();
      _isLoading = false;
      notifyListeners();
      return true;
    } on Failure catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _email = null;
    _error = null;
    notifyListeners();
  }
}
