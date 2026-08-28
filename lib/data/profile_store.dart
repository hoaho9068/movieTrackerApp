import 'package:shared_preferences/shared_preferences.dart';

/// Loads and saves the local profile (display name) to on-device storage.
class ProfileStore {
  static const _nameKey = 'profile_name';

  Future<String> loadName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey) ?? 'Movie Fan';
  }

  Future<void> saveName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
  }
}
