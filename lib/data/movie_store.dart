import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

/// Loads and saves the movie list to on-device local storage.
class MovieStore {
  static const _prefsKey = 'movies';

  Future<List<Movie>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return [];
    return Movie.decodeList(raw);
  }

  Future<void> save(List<Movie> movies) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, Movie.encodeList(movies));
  }
}
