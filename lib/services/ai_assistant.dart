import '../services/database_service.dart';
import '../utils/date_utils.dart';

class DailyAnalysis {
  final int score;
  final String summary;
  final String suggestions;

  const DailyAnalysis({
    this.score = 0,
    this.summary = '',
    this.suggestions = '',
  });
}

class AiAssistant {
  Future<DailyAnalysis> analyze(DateTime date) async {
    final s = DatabaseService();

    final dateStr = formatDate(date);
    final yesterdayStr = formatDate(date.subtract(const Duration(days: 1)));

    final learningRecords = await s.learningDao.getByDate(dateStr);
    final yesterdayMinutes = await s.learningDao.getTotalMinutesByDate(yesterdayStr);
    final habitCompleted = await s.habitDao.getCompletedCountForDate(dateStr);
    final habitTotal = await s.habitDao.getTotalActiveCount();
    final mealTypes = await s.dietDao.getEatenMealTypes(dateStr);

    final totalMinutes = learningRecords.fold<int>(0, (s, r) => s + r.durationMinutes);
    final completedCount = learningRecords.where((r) => r.completed == 1).length;
    final completionRate = learningRecords.isEmpty ? 1.0 : completedCount / learningRecords.length;

    final habitRate = habitTotal > 0 ? habitCompleted / habitTotal : 0.0;
    final dietOk = mealTypes.length >= 3;

    final score = _calculateScore(totalMinutes, habitRate, dietOk);
    final summary = _generateSummary(totalMinutes, completionRate, completedCount, learningRecords.length, habitCompleted, habitTotal, mealTypes.length, yesterdayMinutes);
    final suggestions = _generateSuggestions(totalMinutes, habitRate, mealTypes.length, learningRecords);

    return DailyAnalysis(score: score, summary: summary, suggestions: suggestions);
  }

  int _calculateScore(int totalMinutes, double habitRate, bool dietOk) {
    int score = 0;
    if (totalMinutes >= 120) score += 2;
    else if (totalMinutes >= 60) score += 1;
    if (habitRate >= 0.8) score += 1;
    if (dietOk) score += 1;
    return score.clamp(0, 5);
  }

  String _generateSummary(
    int totalMinutes,
    double completionRate,
    int completed,
    int total,
    int habitCompleted,
    int habitTotal,
    int mealTypeCount,
    int yesterdayMinutes,
  ) {
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;

    String text = '';

    if (totalMinutes == 0) {
      text += '今天还没有学习记录哦，抓紧时间开始吧！';
    } else if (totalMinutes < 30) {
      text += '今天只学习了$mins分钟，有点少哦。';
    } else {
      text += '今天学习了${hours > 0 ? "$hours小时" : ""}${mins > 0 ? "$mins分钟" : ""}';
      if (total > 0) {
        text += '，完成了 $completed/$total 个目标';
        if (completionRate == 1.0) {
          text += '，全部完成太棒了！';
        } else if (completionRate >= 0.5) {
          text += '，进展不错。';
        } else {
          text += '，继续加油。';
        }
      }
    }

    if (yesterdayMinutes > 0 && totalMinutes > 0) {
      if (totalMinutes > yesterdayMinutes) {
        text += ' 比昨天多学了${totalMinutes - yesterdayMinutes}分钟，在进步！';
      } else if (totalMinutes < yesterdayMinutes) {
        text += ' 比昨天少了${yesterdayMinutes - totalMinutes}分钟，注意保持节奏。';
      }
    }

    if (habitTotal > 0) {
      text += ' 习惯完成了 $habitCompleted/$habitTotal 个。';
    }

    if (mealTypeCount >= 3) {
      text += ' 饮食三餐都有记录，均衡。';
    } else if (mealTypeCount > 0) {
      text += ' 今天只记录了${mealTypeCount}餐，记得按时吃饭。';
    }

    return text;
  }

  String _generateSuggestions(
    int totalMinutes,
    double habitRate,
    int mealTypeCount,
    List learningRecords,
  ) {
    final suggestions = <String>[];

    if (totalMinutes < 60) {
      suggestions.add('建议每天至少学习1小时，可以试试用番茄钟分段专注');
    }
    if (habitRate < 0.6) {
      suggestions.add('习惯完成率偏低，不妨挑2-3个核心习惯先坚持起来');
    }
    if (mealTypeCount < 3) {
      suggestions.add('记得记录三餐，有助于养成规律饮食的习惯');
    }
    if (totalMinutes >= 120 && mealTypeCount >= 3) {
      suggestions.add('今天表现非常全面，保持这个节奏！');
    }

    return suggestions.isEmpty ? '今天表现不错，各方面都很均衡！' : suggestions.join(' ');
  }
}
