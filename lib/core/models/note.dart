class Note {
  final String id;
  final String userId;
  final String lessonId;
  final String content;
  final String? verseReference;
  final int? startOffset;
  final int? endOffset;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const Note({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.content,
    this.verseReference,
    this.startOffset,
    this.endOffset,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      lessonId: json['lesson_id'] as String,
      content: json['content'] as String,
      verseReference: json['verse_reference'] as String?,
      startOffset: json['start_offset'] as int?,
      endOffset: json['end_offset'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isSynced: json['is_synced'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'lesson_id': lessonId,
      'content': content,
      'verse_reference': verseReference,
      'start_offset': startOffset,
      'end_offset': endOffset,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced,
    };
  }

  Note copyWith({
    String? id,
    String? userId,
    String? lessonId,
    String? content,
    String? verseReference,
    int? startOffset,
    int? endOffset,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return Note(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      lessonId: lessonId ?? this.lessonId,
      content: content ?? this.content,
      verseReference: verseReference ?? this.verseReference,
      startOffset: startOffset ?? this.startOffset,
      endOffset: endOffset ?? this.endOffset,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Note && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
