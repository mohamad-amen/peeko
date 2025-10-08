import 'package:shared_preferences/shared_preferences.dart';

/// Handles local user authentication data
class AuthService {
  final SharedPreferences _preferences;

  const AuthService(this._preferences);

  /// save user data and token locally
  Future<void> signInLocally({required String token}) async {
    await _preferences.setString('token', token);
    await _preferences.setBool('isUserSignedIn', true);
  }

  /// clear local user data and token
  Future<void> signOutLocally() async {
    await _preferences.remove('token');
    await _preferences.setBool('isUserSignedIn', false);
  }

  bool get isUserSignedIn {
    return _preferences.getBool('isUserSignedIn') ?? false;
  }

  String? get token {
    return _preferences.getString('token');
  }
}
