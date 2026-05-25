import 'package:sqflite/sqflite.dart';
import '../../models/diary_entry.dart';

class DiaryDao {
  final Database db;

  DiaryDao(this.db);

  Future<int> insert(DiaryEntry entry) async {
    return await db.insert('diary_entries', entry.toMap());
  }

  Future<int> update(DiaryEntry entry) async {
    return await db.update(
      'diary_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> delete(int id) async {
    return await db.delete('diary_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<DiaryEntry?> getById(int id) async {
    final results = await db.query('diary_entries', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return DiaryEntry.fromMap(results.first);
  }

  Future<List<DiaryEntry>> getAll({int limit = 50, int offset = 0}) async {
    final results = await db.query(
      'diary_entries',
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );
    return results.map((e) => DiaryEntry.fromMap(e)).toList();
  }

  Future<List<DiaryEntry>> search(String keyword) async {
    final results = await db.query(
      'diary_entries',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'created_at DESC',
    );
    return results.map((e) => DiaryEntry.fromMap(e)).toList();
  }

  Future<List<DiaryEntry>> getByDate(String date) async {
    final results = await db.query(
      'diary_entries',
      where: "date(created_at) = date(?)",
      whereArgs: [date],
      orderBy: 'created_at DESC',
    );
    return results.map((e) => DiaryEntry.fromMap(e)).toList();
  }
}
