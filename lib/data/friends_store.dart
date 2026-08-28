import 'package:shared_preferences/shared_preferences.dart';

import '../models/friend.dart';

/// Loads and saves the friends list to on-device local storage.
class FriendsStore {
  static const _prefsKey = 'friends';

  Future<List<Friend>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return [];
    return Friend.decodeList(raw);
  }

  Future<void> save(List<Friend> friends) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, Friend.encodeList(friends));
  }
}
