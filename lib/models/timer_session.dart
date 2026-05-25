class TimerSession {
  final int? id;
  final String taskType;
  final String taskName;
  final int durationMinutes;
  final int completed;
  final String sessionDate;
  final String startedAt;
  final String? endedAt;

  TimerSession({
    this.id,
    this.taskType = 'custom',
    this.taskName = '',
    this.durationMinutes = 0,
    this.completed = 0,
    this.sessionDate = '',
    this.startedAt = '',
    this.endedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'task_type': taskType,
        'task_name': taskName,
        'duration_minutes': durationMinutes,
        'completed': completed,
        'session_date': sessionDate,
        'started_at': startedAt,
        'ended_at': endedAt,
      };

  factory TimerSession.fromMap(Map<String, dynamic> map) => TimerSession(
        id: map['id'] as int?,
        taskType: map['task_type'] as String? ?? 'custom',
        taskName: map['task_name'] as String? ?? '',
        durationMinutes: map['duration_minutes'] as int? ?? 0,
        completed: map['completed'] as int? ?? 0,
        sessionDate: map['session_date'] as String? ?? '',
        startedAt: map['started_at'] as String? ?? '',
        endedAt: map['ended_at'] as String?,
      );
}
