class JournalEntry {
  final int id;
  final String title;
  final String content;
  final DateTime createdAt;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  // Convert JSON to JournalEntry object safely
  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? '',   // handle null
      content: (json['content'] as String?) ?? '', // handle null
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),                      // fallback if null
    );
  }

  // Convert JournalEntry object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create a copy with modified fields
  JournalEntry copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
