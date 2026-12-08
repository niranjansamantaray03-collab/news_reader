import 'package:news_reader/core/errors/failures.dart';
import 'package:news_reader/core/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mock authentication - no backend. Any well-formed email/password is accepted.
class AuthRepository {
  AuthRepository(this._prefs);

  static const _sessionKey = 'session_email';
  final SharedPreferences _prefs;

  /// Returns the signed-in email if a session was persisted, else null.
  String? savedSession() => _prefs.getString(_sessionKey);

  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (Validators.email(email) != null ||
        Validators.password(password) != null) {
      throw const AuthFailure('Invalid email or password.');
    }
    if (remember) {
      await _prefs.setString(_sessionKey, email.trim());
    } else {
      await _prefs.remove(_sessionKey);
    }
  }

  Future<void> logout() => _prefs.remove(_sessionKey);
}
