import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Synchronous accessor — assumes [database] has been awaited at least once.
  Database get databaseSync {
    assert(_database != null, 'DatabaseHelper.database must be awaited before using databaseSync');
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'life_tracker.db');
    return await openDatabase(path, version: 3, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE diary_entries (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        title      TEXT    NOT NULL DEFAULT '',
        content    TEXT    NOT NULL DEFAULT '',
        mood       TEXT    DEFAULT '',
        image_path TEXT    DEFAULT '',
        created_at TEXT    NOT NULL,
        updated_at TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE learning_records (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        subject          TEXT    NOT NULL,
        duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
        goal             TEXT    DEFAULT '',
        notes            TEXT    DEFAULT '',
        image_path       TEXT    DEFAULT '',
        completed        INTEGER NOT NULL DEFAULT 0,
        record_date      TEXT    NOT NULL,
        created_at       TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        description TEXT    DEFAULT '',
        color       TEXT    NOT NULL DEFAULT '#4CAF50',
        icon        TEXT    NOT NULL DEFAULT 'check',
        sort_order  INTEGER NOT NULL DEFAULT 0,
        is_active   INTEGER NOT NULL DEFAULT 1,
        created_at  TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_logs (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id  INTEGER NOT NULL,
        log_date  TEXT    NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        note      TEXT    DEFAULT '',
        FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE,
        UNIQUE(habit_id, log_date)
      )
    ''');

    await db.execute('''
      CREATE TABLE diet_records (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        meal_type    TEXT    NOT NULL,
        food_content TEXT    NOT NULL,
        calories     INTEGER DEFAULT 0,
        image_path   TEXT    DEFAULT '',
        notes        TEXT    DEFAULT '',
        record_date  TEXT    NOT NULL,
        created_at   TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE timer_sessions (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        task_type       TEXT    NOT NULL,
        task_name       TEXT    DEFAULT '',
        duration_minutes INTEGER NOT NULL,
        completed       INTEGER NOT NULL DEFAULT 0,
        session_date    TEXT    NOT NULL,
        started_at      TEXT    NOT NULL,
        ended_at        TEXT
      )
    ''');

    await db.execute('CREATE INDEX idx_diary_created ON diary_entries(created_at DESC)');
    await db.execute('CREATE INDEX idx_learning_date ON learning_records(record_date)');
    await db.execute('CREATE INDEX idx_habit_logs_date ON habit_logs(habit_id, log_date)');
    await db.execute('CREATE INDEX idx_diet_date ON diet_records(record_date)');
    await db.execute('CREATE INDEX idx_timer_date ON timer_sessions(session_date)');

    // v3: user & settings
    await _createUserTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("DROP TABLE IF EXISTS exercise_records");
      await db.execute("ALTER TABLE diary_entries ADD COLUMN image_path TEXT DEFAULT ''");
      await db.execute("ALTER TABLE learning_records ADD COLUMN image_path TEXT DEFAULT ''");
      await db.execute("ALTER TABLE diet_records ADD COLUMN image_path TEXT DEFAULT ''");
    }
    if (oldVersion < 3) {
      await _createUserTables(db);
    }
  }

  Future<void> _createUserTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        wechat_open_id  TEXT    NOT NULL UNIQUE,
        wechat_union_id TEXT,
        nickname        TEXT    NOT NULL DEFAULT '',
        avatar_url      TEXT    NOT NULL DEFAULT '',
        access_token    TEXT,
        token_expires_at TEXT,
        last_login_at   TEXT    NOT NULL,
        created_at      TEXT    NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_settings (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id  INTEGER NOT NULL,
        key      TEXT    NOT NULL,
        value    TEXT    NOT NULL DEFAULT '',
        UNIQUE(user_id, key)
      )
    ''');
  }
}
