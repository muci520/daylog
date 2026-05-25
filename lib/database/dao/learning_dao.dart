import 'package:sqflite/sqflite.dart';
import '../../models/learning_record.dart';

class LearningDao {
  final Database db;

  LearningDao(this.db);

  Future<int> insert(LearningRecord record) async {
    return await db.insert('learning_records', record.toMap());
  }

  Future<int> update(LearningRecord record) async {
    return await db.update(
      'learning_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> delete(int id) async {
    return await db.delete('learning_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<LearningRecord?> getById(int id) async {
    final results = await db.query('learning_records', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return LearningRecord.fromMap(results.first);
  }

  Future<List<LearningRecord>> getByDate(String date) async {
    final results = await db.query(
      'learning_records',
      where: 'record_date = ?',
      whereArgs: [date],
      orderBy: 'created_at DESC',
    );
    return results.map((e) => LearningRecord.fromMap(e)).toList();
  }

  Future<int> getTotalMinutesByDate(String date) async {
    final result = await db.rawQuery(
      'SELECT SUM(duration_minutes) as total FROM learning_records WHERE record_date = ?',
      [date],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<int> getTotalMinutesByDateRange(String startDate, String endDate) async {
    final result = await db.rawQuery(
      'SELECT SUM(duration_minutes) as total FROM learning_records WHERE record_date BETWEEN ? AND ?',
      [startDate, endDate],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getGroupedBySubject(String startDate, String endDate) async {
    return await db.rawQuery(
      'SELECT subject, SUM(duration_minutes) as total FROM learning_records WHERE record_date BETWEEN ? AND ? GROUP BY subject ORDER BY total DESC',
      [startDate, endDate],
    );
  }

  Future<Map<String, int>> getCompletionStats(String startDate, String endDate) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total, SUM(completed) as done FROM learning_records WHERE record_date BETWEEN ? AND ?',
      [startDate, endDate],
    );
    return {
      'total': (result.first['total'] as int?) ?? 0,
      'done': (result.first['done'] as int?) ?? 0,
    };
  }

  Future<Map<String, int>> getDailyMinutesForMonth(int year, int month) async {
    final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
    final nextMonth = month == 12 ? 1 : month + 1;
    final nextYear = month == 12 ? year + 1 : year;
    final endDate = '$nextYear-${nextMonth.toString().padLeft(2, '0')}-01';

    final results = await db.rawQuery(
      'SELECT record_date, SUM(duration_minutes) as total FROM learning_records WHERE record_date >= ? AND record_date < ? GROUP BY record_date',
      [startDate, endDate],
    );
    final Map<String, int> dailyMinutes = {};
    for (final row in results) {
      dailyMinutes[row['record_date'] as String] = (row['total'] as int?) ?? 0;
    }
    return dailyMinutes;
  }

  Future<List<String>> getAllSubjects() async {
    final results = await db.rawQuery(
      'SELECT DISTINCT subject FROM learning_records ORDER BY subject',
    );
    return results.map((e) => e['subject'] as String).toList();
  }
}
