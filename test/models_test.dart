import 'package:flutter_test/flutter_test.dart';
import 'package:project_app/models/diary_entry.dart';
import 'package:project_app/models/habit.dart';
import 'package:project_app/models/habit_log.dart';
import 'package:project_app/models/learning_record.dart';
import 'package:project_app/models/diet_record.dart';
import 'package:project_app/models/timer_session.dart';
import 'package:project_app/models/user.dart';

void main() {
  group('DiaryEntry', () {
    test('toMap and fromMap roundtrip', () {
      final entry = DiaryEntry(
        id: 1,
        title: '测试日记',
        content: '今天学习了Flutter',
        mood: '😊',
        imagePath: '/path/to/image.jpg',
        createdAt: '2025-01-15T10:00:00',
        updatedAt: '2025-01-15T10:30:00',
      );

      final map = entry.toMap();
      final restored = DiaryEntry.fromMap(map);

      expect(restored.id, entry.id);
      expect(restored.title, entry.title);
      expect(restored.content, entry.content);
      expect(restored.mood, entry.mood);
      expect(restored.imagePath, entry.imagePath);
      expect(restored.createdAt, entry.createdAt);
      expect(restored.updatedAt, entry.updatedAt);
    });

    test('default values', () {
      final entry = DiaryEntry();
      expect(entry.title, '');
      expect(entry.content, '');
      expect(entry.mood, '');
      expect(entry.imagePath, '');
    });

    test('copyWith preserves unchanged fields', () {
      final entry = DiaryEntry(id: 1, title: 'original');
      final updated = entry.copyWith(title: 'updated');
      expect(updated.id, 1);
      expect(updated.title, 'updated');
      expect(updated.content, ''); // default preserved
    });
  });

  group('Habit', () {
    test('toMap and fromMap roundtrip', () {
      final habit = Habit(
        id: 1,
        name: '晨跑',
        description: '每天早上跑3公里',
        color: '#FF5733',
        icon: 'run',
        sortOrder: 1,
        isActive: 1,
        createdAt: '2025-01-01T08:00:00',
      );

      final map = habit.toMap();
      final restored = Habit.fromMap(map);

      expect(restored.id, habit.id);
      expect(restored.name, habit.name);
      expect(restored.color, '#FF5733');
      expect(restored.sortOrder, 1);
      expect(restored.isActive, 1);
    });

    test('default color', () {
      final habit = Habit();
      expect(habit.color, '#4CAF50');
      expect(habit.isActive, 1);
    });
  });

  group('LearningRecord', () {
    test('toMap and fromMap roundtrip', () {
      final record = LearningRecord(
        id: 1,
        subject: 'Flutter',
        durationMinutes: 120,
        goal: '完成首页开发',
        notes: '进度顺利',
        imagePath: '',
        completed: 1,
        recordDate: '2025-01-15',
        createdAt: '2025-01-15T09:00:00',
      );

      final map = record.toMap();
      final restored = LearningRecord.fromMap(map);

      expect(restored.subject, 'Flutter');
      expect(restored.durationMinutes, 120);
      expect(restored.completed, 1);
    });
  });

  group('DietRecord', () {
    test('toMap and fromMap roundtrip', () {
      final record = DietRecord(
        id: 1,
        mealType: '早餐',
        foodContent: '面包、牛奶',
        calories: 350,
        imagePath: '',
        notes: '',
        recordDate: '2025-01-15',
        createdAt: '2025-01-15T08:00:00',
      );

      final map = record.toMap();
      final restored = DietRecord.fromMap(map);

      expect(restored.mealType, '早餐');
      expect(restored.calories, 350);
    });
  });

  group('TimerSession', () {
    test('toMap and fromMap roundtrip', () {
      final session = TimerSession(
        id: 1,
        taskType: 'learning',
        taskName: 'Flutter学习',
        durationMinutes: 25,
        completed: 1,
        sessionDate: '2025-01-15',
        startedAt: '2025-01-15T14:00:00',
        endedAt: '2025-01-15T14:25:00',
      );

      final map = session.toMap();
      final restored = TimerSession.fromMap(map);

      expect(restored.taskType, 'learning');
      expect(restored.durationMinutes, 25);
      expect(restored.completed, 1);
    });
  });

  group('User', () {
    test('toMap and fromMap roundtrip', () {
      final user = User(
        id: 1,
        wechatOpenId: 'o1_abc123',
        wechatUnionId: 'union_xyz',
        nickname: '测试用户',
        avatarUrl: 'https://example.com/avatar.png',
        accessToken: 'jwt_token_here',
        lastLoginAt: '2025-01-15T12:00:00',
        createdAt: '2025-01-15T12:00:00',
      );

      final map = user.toMap();
      final restored = User.fromMap(map);

      expect(restored.wechatOpenId, 'o1_abc123');
      expect(restored.nickname, '测试用户');
      expect(restored.accessToken, 'jwt_token_here');
    });

    test('copyWith overrides specific fields', () {
      final user = User(nickname: 'old');
      final updated = user.copyWith(nickname: 'new');
      expect(updated.nickname, 'new');
      expect(updated.wechatOpenId, ''); // unchanged
    });
  });

  group('HabitLog', () {
    test('toMap and fromMap roundtrip', () {
      final log = HabitLog(
        id: 1,
        habitId: 1,
        logDate: '2025-01-15',
        completed: 1,
        note: '今天跑了3公里',
      );

      final map = log.toMap();
      final restored = HabitLog.fromMap(map);
      expect(restored.habitId, 1);
      expect(restored.completed, 1);
      expect(restored.logDate, '2025-01-15');
    });
  });
}
