import 'package:sqflite/sqflite.dart';
import '../../models/user.dart';

class UserDao {
  final Database db;

  UserDao(this.db);

  /// Insert a new user.
  Future<int> insert(User user) async {
    return await db.insert('users', user.toMap());
  }

  /// Update an existing user.
  Future<int> update(User user) async {
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Get user by id.
  Future<User?> getById(int id) async {
    final results = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  /// Get the most recently logged-in user.
  Future<User?> getLatest() async {
    final results = await db.query(
      'users',
      orderBy: 'last_login_at DESC',
      limit: 1,
    );
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  /// Get user by WeChat openId.
  Future<User?> getByOpenId(String openId) async {
    final results = await db.query(
      'users',
      where: 'wechat_open_id = ?',
      whereArgs: [openId],
    );
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  /// Delete user.
  Future<int> delete(int id) async {
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete all users (logout).
  Future<int> deleteAll() async {
    return await db.delete('users');
  }

  /// Upsert: insert if new openId, update if exists.
  Future<User> upsert(User user) async {
    final existing = await getByOpenId(user.wechatOpenId);
    if (existing != null) {
      final updated = user.copyWith(id: existing.id);
      await update(updated);
      return updated;
    } else {
      final id = await insert(user);
      return user.copyWith(id: id);
    }
  }
}
