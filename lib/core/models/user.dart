class User {
  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final List<String> downloadedLessons;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isAnonymous;

  const User({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.downloadedLessons = const [],
    required this.createdAt,
    this.lastLoginAt,
    this.isAnonymous = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      downloadedLessons: List<String>.from(json['downloaded_lessons'] ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] != null 
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      isAnonymous: json['is_anonymous'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'downloaded_lessons': downloadedLessons,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'is_anonymous': isAnonymous,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    List<String>? downloadedLessons,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isAnonymous,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      downloadedLessons: downloadedLessons ?? this.downloadedLessons,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isAnonymous: isAnonymous ?? this.isAnonymous,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
