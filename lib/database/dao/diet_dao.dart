import 'package:sqflite/sqflite.dart';
import '../../models/diet_record.dart';

class DietDao {
  final Database db;

  DietDao(this.db);

  Future<int> insert(DietRecord record) async {
    return await db.insert('diet_records', record.toMap());
  }

  Future<int> update(DietRecord record) async {
    return await db.update('diet_records', record.toMap(),
        where: 'id = ?', whereArgs: [record.id]);
  }

  Future<int> delete(int id) async {
    return await db.delete('diet_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<DietRecord>> getByDate(String date) async {
    final results = await db.query('diet_records',
        where: 'record_date = ?', whereArgs: [date], orderBy: 'created_at ASC');
    return results.map((e) => DietRecord.fromMap(e)).toList();
  }

  Future<DietRecord?> getByMealType(String date, String mealType) async {
    final results = await db.query('diet_records',
        where: 'record_date = ? AND meal_type = ?',
        whereArgs: [date, mealType]);
    if (results.isEmpty) return null;
    return DietRecord.fromMap(results.first);
  }

  Future<int> getTotalCaloriesByDate(String date) async {
    final result = await db.rawQuery(
      'SELECT SUM(calories) as total FROM diet_records WHERE record_date = ?',
      [date],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<List<String>> getEatenMealTypes(String date) async {
    final results = await db.rawQuery(
      'SELECT DISTINCT meal_type FROM diet_records WHERE record_date = ?',
      [date],
    );
    return results.map((e) => e['meal_type'] as String).toList();
  }

  Future<DietRecord?> getLastForMealType(String mealType) async {
    final results = await db.query(
      'diet_records',
      where: 'meal_type = ? AND calories > 0',
      whereArgs: [mealType],
      orderBy: 'record_date DESC, created_at DESC',
      limit: 1,
    );
    if (results.isEmpty) return null;
    return DietRecord.fromMap(results.first);
  }
}
