class DiaryEntry {
  final int? id;
  final String title;
  final String content;
  final String mood;
  final String imagePath;
  final String createdAt;
  final String updatedAt;

  DiaryEntry({
    this.id,
    this.title = '',
    this.content = '',
    this.mood = '',
    this.imagePath = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'mood': mood,
        'image_path': imagePath,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory DiaryEntry.fromMap(Map<String, dynamic> map) => DiaryEntry(
        id: map['id'] as int?,
        title: map['title'] as String? ?? '',
        content: map['content'] as String? ?? '',
        mood: map['mood'] as String? ?? '',
        imagePath: map['image_path'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );

  DiaryEntry copyWith({
    int? id,
    String? title,
    String? content,
    String? mood,
    String? imagePath,
    String? createdAt,
    String? updatedAt,
  }) =>
      DiaryEntry(
        id: id ?? this.id,
        title: title ?? this.title,
        content: content ?? this.content,
        mood: mood ?? this.mood,
        imagePath: imagePath ?? this.imagePath,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
