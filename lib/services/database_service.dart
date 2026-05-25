import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/dao/diary_dao.dart';
import '../database/dao/learning_dao.dart';
import '../database/dao/habit_dao.dart';
import '../database/dao/diet_dao.dart';
import '../database/dao/timer_dao.dart';
import '../database/dao/user_dao.dart';

/// Singleton service providing lazy-cached DAO instances.
///
/// Assumes [DatabaseHelper] has been initialized at least once before first use
/// (which happens in `main.dart` via provider initialization).
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  DiaryDao? _diaryDao;
  LearningDao? _learningDao;
  HabitDao? _habitDao;
  DietDao? _dietDao;
  TimerDao? _timerDao;
  UserDao? _userDao;

  DiaryDao get diaryDao => _diaryDao ??= DiaryDao(db);
  LearningDao get learningDao => _learningDao ??= LearningDao(db);
  HabitDao get habitDao => _habitDao ??= HabitDao(db);
  DietDao get dietDao => _dietDao ??= DietDao(db);
  TimerDao get timerDao => _timerDao ??= TimerDao(db);
  UserDao get userDao => _userDao ??= UserDao(db);

  /// Synchronous database access — assumes [DatabaseHelper] is initialized.
  Database get db => DatabaseHelper().databaseSync;
}
