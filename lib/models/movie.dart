import 'dart:convert';

/// The rating categories every movie is scored on, 1-10 each.
const List<String> ratingCategories = ['Humor', 'Plot', 'Enjoyability'];

class Movie {
  Movie({
    required this.id,
    required this.title,
    required this.dateWatched,
    required this.ratings,
    this.notes = '',
  });

  final String id;
  final String title;
  final DateTime dateWatched;

  /// Category name -> rating (1-10).
  final Map<String, int> ratings;
  final String notes;

  double get overallRating {
    if (ratings.isEmpty) return 0;
    final sum = ratings.values.fold<int>(0, (a, b) => a + b);
    return sum / ratings.length;
  }

  Movie copyWith({
    String? title,
    DateTime? dateWatched,
    Map<String, int>? ratings,
    String? notes,
  }) {
    return Movie(
      id: id,
      title: title ?? this.title,
      dateWatched: dateWatched ?? this.dateWatched,
      ratings: ratings ?? this.ratings,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateWatched': dateWatched.toIso8601String(),
        'ratings': ratings,
        'notes': notes,
      };

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as String,
      title: json['title'] as String,
      dateWatched: DateTime.parse(json['dateWatched'] as String),
      ratings: Map<String, int>.from(json['ratings'] as Map),
      notes: json['notes'] as String? ?? '',
    );
  }

  static String encodeList(List<Movie> movies) =>
      jsonEncode(movies.map((m) => m.toJson()).toList());

  static List<Movie> decodeList(String source) {
    final decoded = jsonDecode(source) as List;
    return decoded
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
