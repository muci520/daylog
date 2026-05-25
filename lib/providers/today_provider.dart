import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../utils/date_utils.dart';

class TodaySummary {
  final int learningMinutes;
  final int habitCompleted;
  final int habitTotal;
  final int dietCalories;
  final int mealTypeCount;
  final int tomatoCount;
  final int focusMinutes;

  const TodaySummary({
    this.learningMinutes = 0,
    this.habitCompleted = 0,
    this.habitTotal = 0,
    this.dietCalories = 0,
    this.mealTypeCount = 0,
    this.tomatoCount = 0,
    this.focusMinutes = 0,
  });

  double get habitProgress => habitTotal > 0 ? habitCompleted / habitTotal : 0;
  bool get dietOk => mealTypeCount >= 3;
}

class TodayProvider extends ChangeNotifier {
  TodaySummary _summary = const TodaySummary();
  TodaySummary get summary => _summary;

  Future<void> init() async {
    await refresh();
  }

  Future<void> refresh() async {
    final s = DatabaseService();
    final date = todayStr();

    final results = await Future.wait([
      s.learningDao.getTotalMinutesByDate(date),
      s.habitDao.getCompletedCountForDate(date),
      s.habitDao.getTotalActiveCount(),
      s.dietDao.getTotalCaloriesByDate(date),
      s.dietDao.getEatenMealTypes(date),
      s.timerDao.getCompletedCountByDate(date),
      s.timerDao.getTotalMinutesByDate(date),
    ]);

    _summary = TodaySummary(
      learningMinutes: results[0] as int,
      habitCompleted: results[1] as int,
      habitTotal: results[2] as int,
      dietCalories: results[3] as int,
      mealTypeCount: (results[4] as List<String>).length,
      tomatoCount: results[5] as int,
      focusMinutes: results[6] as int,
    );
    notifyListeners();
  }

  Future<Map<String, int>> getMonthlyLearningMinutes(int year, int month) async {
    return await DatabaseService().learningDao.getDailyMinutesForMonth(year, month);
  }
}
