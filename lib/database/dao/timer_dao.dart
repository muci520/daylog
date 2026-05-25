import 'package:sqflite/sqflite.dart';
import '../../models/timer_session.dart';

class TimerDao {
  final Database db;

  TimerDao(this.db);

  Future<int> insert(TimerSession session) async {
    return await db.insert('timer_sessions', session.toMap());
  }

  Future<int> update(TimerSession session) async {
    return await db.update('timer_sessions', session.toMap(),
        where: 'id = ?', whereArgs: [session.id]);
  }

  Future<List<TimerSession>> getByDate(String date) async {
    final results = await db.query('timer_sessions',
        where: 'session_date = ?', whereArgs: [date], orderBy: 'started_at DESC');
    return results.map((e) => TimerSession.fromMap(e)).toList();
  }

  Future<int> getCompletedCountByDate(String date) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM timer_sessions WHERE session_date = ? AND completed = 1',
      [date],
    );
    return (result.first['cnt'] as int?) ?? 0;
  }

  Future<int> getTotalMinutesByDate(String date) async {
    final result = await db.rawQuery(
      'SELECT SUM(duration_minutes) as total FROM timer_sessions WHERE session_date = ? AND completed = 1',
      [date],
    );
    return (result.first['total'] as int?) ?? 0;
  }
}
