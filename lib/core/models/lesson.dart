class Lesson {
  final String id;
  final String title;
  final String content;
  final String author;
  final DateTime date;
  final List<String> scriptureReferences;
  final String? imageUrl;
  final bool isDownloaded;
  final DateTime? downloadedAt;
  final String? book;
  final String? topic;

  const Lesson({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.date,
    required this.scriptureReferences,
    this.imageUrl,
    this.isDownloaded = false,
    this.downloadedAt,
    this.book,
    this.topic,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      author: json['author'] as String,
      date: DateTime.parse(json['date'] as String),
      scriptureReferences: List<String>.from(json['scripture_references'] ?? []),
      imageUrl: json['image_url'] as String?,
      isDownloaded: json['is_downloaded'] as bool? ?? false,
      downloadedAt: json['downloaded_at'] != null 
          ? DateTime.parse(json['downloaded_at'] as String)
          : null,
      book: json['book'] as String?,
      topic: json['topic'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'date': date.toIso8601String(),
      'scripture_references': scriptureReferences,
      'image_url': imageUrl,
      'is_downloaded': isDownloaded,
      'downloaded_at': downloadedAt?.toIso8601String(),
      'book': book,
      'topic': topic,
    };
  }

  Lesson copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    DateTime? date,
    List<String>? scriptureReferences,
    String? imageUrl,
    bool? isDownloaded,
    DateTime? downloadedAt,
    String? book,
    String? topic,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      date: date ?? this.date,
      scriptureReferences: scriptureReferences ?? this.scriptureReferences,
      imageUrl: imageUrl ?? this.imageUrl,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      book: book ?? this.book,
      topic: topic ?? this.topic,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lesson && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
