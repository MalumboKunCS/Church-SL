class Highlight {
  final String id;
  final String userId;
  final String lessonId;
  final String text;
  final int startOffset;
  final int endOffset;
  final String color;
  final String? verseReference;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isSynced;

  Highlight({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.text,
    required this.startOffset,
    required this.endOffset,
    required this.color,
    this.verseReference,
    required this.createdAt,
    this.updatedAt,
    this.isSynced = true,
  });

  factory Highlight.fromJson(Map<String, dynamic> json) {
    return Highlight(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      lessonId: json['lesson_id'] as String,
      text: json['text'] as String,
      startOffset: json['start_offset'] as int,
      endOffset: json['end_offset'] as int,
      color: json['color'] as String,
      verseReference: json['verse_reference'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isSynced: json['is_synced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'lesson_id': lessonId,
      'text': text,
      'start_offset': startOffset,
      'end_offset': endOffset,
      'color': color,
      'verse_reference': verseReference,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_synced': isSynced,
    };
  }

  Highlight copyWith({
    String? id,
    String? userId,
    String? lessonId,
    String? text,
    int? startOffset,
    int? endOffset,
    String? color,
    String? verseReference,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return Highlight(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      lessonId: lessonId ?? this.lessonId,
      text: text ?? this.text,
      startOffset: startOffset ?? this.startOffset,
      endOffset: endOffset ?? this.endOffset,
      color: color ?? this.color,
      verseReference: verseReference ?? this.verseReference,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Highlight &&
        other.id == id &&
        other.userId == userId &&
        other.lessonId == lessonId &&
        other.text == text &&
        other.startOffset == startOffset &&
        other.endOffset == endOffset &&
        other.color == color &&
        other.verseReference == verseReference &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isSynced == isSynced;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      lessonId,
      text,
      startOffset,
      endOffset,
      color,
      verseReference,
      createdAt,
      updatedAt,
      isSynced,
    );
  }

  @override
  String toString() {
    return 'Highlight(id: $id, userId: $userId, lessonId: $lessonId, text: $text, startOffset: $startOffset, endOffset: $endOffset, color: $color, verseReference: $verseReference, createdAt: $createdAt, updatedAt: $updatedAt, isSynced: $isSynced)';
  }
}