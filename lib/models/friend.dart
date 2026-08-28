import 'dart:convert';

class Friend {
  Friend({
    required this.id,
    required this.name,
    this.notes = '',
  });

  final String id;
  final String name;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'notes': notes,
      };

  factory Friend.fromJson(Map<String, dynamic> json) {
    return Friend(
      id: json['id'] as String,
      name: json['name'] as String,
      notes: json['notes'] as String? ?? '',
    );
  }

  static String encodeList(List<Friend> friends) =>
      jsonEncode(friends.map((f) => f.toJson()).toList());

  static List<Friend> decodeList(String source) {
    final decoded = jsonDecode(source) as List;
    return decoded
        .map((e) => Friend.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
