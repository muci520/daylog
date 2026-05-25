class LearningRecord {
  final int? id;
  final String subject;
  final int durationMinutes;
  final String goal;
  final String notes;
  final String imagePath;
  final int completed;
  final String recordDate;
  final String createdAt;

  LearningRecord({
    this.id,
    this.subject = '',
    this.durationMinutes = 0,
    this.goal = '',
    this.notes = '',
    this.imagePath = '',
    this.completed = 0,
    this.recordDate = '',
    this.createdAt = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'subject': subject,
        'duration_minutes': durationMinutes,
        'goal': goal,
        'notes': notes,
        'image_path': imagePath,
        'completed': completed,
        'record_date': recordDate,
        'created_at': createdAt,
      };

  factory LearningRecord.fromMap(Map<String, dynamic> map) => LearningRecord(
        id: map['id'] as int?,
        subject: map['subject'] as String? ?? '',
        durationMinutes: map['duration_minutes'] as int? ?? 0,
        goal: map['goal'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
        imagePath: map['image_path'] as String? ?? '',
        completed: map['completed'] as int? ?? 0,
        recordDate: map['record_date'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
      );

  LearningRecord copyWith({
    int? id,
    String? subject,
    int? durationMinutes,
    String? goal,
    String? notes,
    String? imagePath,
    int? completed,
    String? recordDate,
    String? createdAt,
  }) =>
      LearningRecord(
        id: id ?? this.id,
        subject: subject ?? this.subject,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        goal: goal ?? this.goal,
        notes: notes ?? this.notes,
        imagePath: imagePath ?? this.imagePath,
        completed: completed ?? this.completed,
        recordDate: recordDate ?? this.recordDate,
        createdAt: createdAt ?? this.createdAt,
      );
}
