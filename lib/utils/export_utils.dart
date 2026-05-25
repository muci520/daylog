import 'dart:convert';
import '../services/database_service.dart';
import 'date_utils.dart';

class ExportUtils {
  static Future<String> exportToJson() async {
    final db = DatabaseService().db;

    final diary = await db.query('diary_entries', orderBy: 'created_at ASC');
    final learning = await db.query('learning_records', orderBy: 'created_at ASC');
    final habits = await db.query('habits', orderBy: 'sort_order ASC');
    final habitLogs = await db.query('habit_logs', orderBy: 'log_date ASC');
    final diets = await db.query('diet_records', orderBy: 'created_at ASC');
    final timerSessions = await db.query('timer_sessions', orderBy: 'started_at ASC');

    final data = {
      'version': 1,
      'exported_at': isoNow(),
      'diary_entries': diary,
      'learning_records': learning,
      'habits': habits,
      'habit_logs': habitLogs,
      'diet_records': diets,
      'timer_sessions': timerSessions,
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  static Future<int> importFromJson(String jsonStr) async {
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    final db = DatabaseService().db;

    // Import in correct order for FK constraints
    final tables = [
      'diary_entries',
      'learning_records',
      'habits',
      'habit_logs',
      'diet_records',
      'timer_sessions',
    ];

    int totalImported = 0;

    await db.transaction((txn) async {
      for (final table in tables) {
        final rows = data[table] as List<dynamic>?;
        if (rows == null) continue;

        // Clear existing data for this table
        await txn.delete(table);

        for (final row in rows) {
          if (row is Map<String, dynamic>) {
            row.remove('id'); // Let auto-increment assign new IDs
            await txn.insert(table, row);
            totalImported++;
          }
        }
      }
    });

    return totalImported;
  }
}
