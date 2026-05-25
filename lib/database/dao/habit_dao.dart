import 'package:sqflite/sqflite.dart';
import '../../models/habit.dart';
import '../../models/habit_log.dart';

class HabitDao {
  final Database db;

  HabitDao(this.db);

  // --- Habits ---

  Future<int> insert(Habit habit) async {
    return await db.insert('habits', habit.toMap());
  }

  Future<int> update(Habit habit) async {
    return await db.update('habits', habit.toMap(),
        where: 'id = ?', whereArgs: [habit.id]);
  }

  Future<int> delete(int id) async {
    return await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Habit>> getActive() async {
    final results = await db.query('habits',
        where: 'is_active = 1', orderBy: 'sort_order ASC');
    return results.map((e) => Habit.fromMap(e)).toList();
  }

  Future<Habit?> getById(int id) async {
    final results = await db.query('habits', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return Habit.fromMap(results.first);
  }

  // --- Habit Logs ---

  Future<bool> toggleLog(int habitId, String date) async {
    final existing = await db.query('habit_logs',
        where: 'habit_id = ? AND log_date = ?',
        whereArgs: [habitId, date]);
    if (existing.isEmpty) {
      await db.insert('habit_logs', {
        'habit_id': habitId,
        'log_date': date,
        'completed': 1,
        'note': '',
      });
      return true;
    } else {
      final current = existing.first['completed'] as int? ?? 0;
      await db.update('habit_logs', {'completed': current == 1 ? 0 : 1},
          where: 'habit_id = ? AND log_date = ?', whereArgs: [habitId, date]);
      return current == 0;
    }
  }

  Future<bool> isCompletedToday(int habitId, String date) async {
    final results = await db.query('habit_logs',
        where: 'habit_id = ? AND log_date = ? AND completed = 1',
        whereArgs: [habitId, date]);
    return results.isNotEmpty;
  }

  Future<int> getCurrentStreak(int habitId) async {
    final results = await db.query('habit_logs',
        where: 'habit_id = ? AND completed = 1',
        whereArgs: [habitId],
        orderBy: 'log_date DESC');
    if (results.isEmpty) return 0;

    int streak = 0;
    String expectedDate = DateTime.now().toIso8601String().split('T')[0];

    // If today is not completed, start checking from yesterday
    if (results.isEmpty || (results.first['log_date'] as String) != expectedDate) {
      // Move back from today, finding the most recent completed date
      for (final row in results) {
        final logDate = row['log_date'] as String;
        if (logDate == expectedDate) break;
        if (logDate.compareTo(expectedDate) < 0) {
          expectedDate = logDate;
          break;
        }
      }
    }

    for (final row in results) {
      final logDate = row['log_date'] as String;
      if (logDate == expectedDate) {
        streak++;
        final dt = DateTime.parse(logDate);
        expectedDate = dt.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
      } else if (streak > 0) {
        break;
      }
    }
    return streak;
  }

  Future<List<HabitLog>> getLogsForMonth(int habitId, int year, int month) async {
    final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
    final nextMonth = month == 12 ? 1 : month + 1;
    final nextYear = month == 12 ? year + 1 : year;
    final endDate = '$nextYear-${nextMonth.toString().padLeft(2, '0')}-01';

    final results = await db.query('habit_logs',
        where: 'habit_id = ? AND log_date >= ? AND log_date < ?',
        whereArgs: [habitId, startDate, endDate],
        orderBy: 'log_date DESC');
    return results.map((e) => HabitLog.fromMap(e)).toList();
  }

  Future<Map<String, bool>> getCompletionMap(int habitId, int year, int month) async {
    final logs = await getLogsForMonth(habitId, year, month);
    final Map<String, bool> map = {};
    for (final log in logs) {
      map[log.logDate] = log.completed == 1;
    }
    return map;
  }

  /// Batch get streaks for multiple habits (one query instead of N).
  Future<Map<int, int>> batchGetStreaks(List<Habit> habits) async {
    if (habits.isEmpty) return {};
    final ids = habits.map((h) => h.id!).toList();
    final placeholders = ids.map((_) => '?').join(',');
    final results = await db.rawQuery(
      'SELECT habit_id, log_date FROM habit_logs WHERE habit_id IN ($placeholders) AND completed = 1 ORDER BY habit_id, log_date DESC',
      ids,
    );

    // Group by habit_id
    final Map<int, List<String>> logsByHabit = {};
    for (final row in results) {
      final hid = row['habit_id'] as int;
      final date = row['log_date'] as String;
      logsByHabit.putIfAbsent(hid, () => []).add(date);
    }

    final Map<int, int> streaks = {};
    final today = DateTime.now().toIso8601String().split('T')[0];

    for (final h in habits) {
      final logs = logsByHabit[h.id!] ?? [];
      if (logs.isEmpty) {
        streaks[h.id!] = 0;
        continue;
      }

      int streak = 0;
      String expected = today;

      // If today not completed, start from yesterday
      if (logs.first != today) {
        // Find the most recent completed date <= today
        String? found;
        for (final d in logs) {
          if (d.compareTo(today) <= 0) {
            found = d;
            break;
          }
        }
        if (found == null) { streaks[h.id!] = 0; continue; }
        expected = found;
      }

      for (final d in logs) {
        if (d == expected) {
          streak++;
          final dt = DateTime.parse(expected);
          expected = dt.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
        } else if (streak > 0) {
          break;
        }
      }
      streaks[h.id!] = streak;
    }
    return streaks;
  }

  /// Batch check today's completions for multiple habits.
  Future<Map<int, bool>> batchGetCompletions(List<Habit> habits, String date) async {
    if (habits.isEmpty) return {};
    final ids = habits.map((h) => h.id!).toList();
    final placeholders = ids.map((_) => '?').join(',');
    final results = await db.rawQuery(
      'SELECT DISTINCT habit_id FROM habit_logs WHERE habit_id IN ($placeholders) AND log_date = ? AND completed = 1',
      [...ids, date],
    );
    final completedIds = results.map((r) => r['habit_id'] as int).toSet();
    return {for (final h in habits) h.id!: completedIds.contains(h.id!)};
  }

  Future<int> getCompletedCountForDate(String date) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM habit_logs WHERE log_date = ? AND completed = 1',
      [date],
    );
    return (result.first['cnt'] as int?) ?? 0;
  }

  Future<int> getTotalActiveCount() async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM habits WHERE is_active = 1',
    );
    return (result.first['cnt'] as int?) ?? 0;
  }
}
