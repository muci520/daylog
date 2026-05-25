class HabitLog {
  final int? id;
  final int habitId;
  final String logDate;
  final int completed;
  final String note;

  HabitLog({
    this.id,
    this.habitId = 0,
    this.logDate = '',
    this.completed = 0,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'habit_id': habitId,
        'log_date': logDate,
        'completed': completed,
        'note': note,
      };

  factory HabitLog.fromMap(Map<String, dynamic> map) => HabitLog(
        id: map['id'] as int?,
        habitId: map['habit_id'] as int? ?? 0,
        logDate: map['log_date'] as String? ?? '',
        completed: map['completed'] as int? ?? 0,
        note: map['note'] as String? ?? '',
      );
}
