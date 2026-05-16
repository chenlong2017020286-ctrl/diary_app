import 'mood.dart';

class DiaryEntry {
  DiaryEntry({
    String? id,
    required this.date,
    required this.mood,
    required this.content,
    List<String>? tags,
    this.aiReflection,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? _generateId(),
        tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final DateTime date;
  final Mood mood;
  final String content;
  final List<String> tags;
  final String? aiReflection;
  final DateTime createdAt;
  final DateTime updatedAt;

  static String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final buf = StringBuffer();
    for (var i = 0; i < 8; i++) {
      buf.write(chars[DateTime.now().microsecondsSinceEpoch % chars.length]);
    }
    return buf.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mood': mood.name,
        'content': content,
        'tags': tags,
        'aiReflection': aiReflection,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        mood: Mood.values.firstWhere((m) => m.name == json['mood']),
        content: json['content'] as String,
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        aiReflection: json['aiReflection'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  DiaryEntry copyWith({
    String? id,
    DateTime? date,
    Mood? mood,
    String? content,
    List<String>? tags,
    String? aiReflection,
  }) =>
      DiaryEntry(
        id: id ?? this.id,
        date: date ?? this.date,
        mood: mood ?? this.mood,
        content: content ?? this.content,
        tags: tags ?? this.tags,
        aiReflection: aiReflection ?? this.aiReflection,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}
