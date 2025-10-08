import 'package:shared_preferences/shared_preferences.dart';

/// Handles local storage operations using SharedPreferences
class LocalStorageService {
  final SharedPreferences _preferences;
  Map? userData;

  LocalStorageService(this._preferences);

  Future<void> saveData(Map userData) async {
    for (final entry in userData.entries) {
      await _preferences.setString(entry.key, entry.value.toString());
    }
    this.userData = userData;
  }

  Future<void> clearAll() async {
    await _preferences.clear();
    userData = null;
  }

  Map getAllData() {
    final data = {};
    final keys = _preferences.getKeys();

    for (final key in keys) {
      if (key != 'isUserSignedIn') {
        final value = _preferences.getString(key);
        if (value != null) {
          data[key] = value;
        }
      }
    }

    userData = data;
    return data;
  }
}
