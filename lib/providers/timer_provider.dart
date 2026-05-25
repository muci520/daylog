import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../models/timer_session.dart';
import '../utils/date_utils.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _timer;
  TimerSession? _currentSession;

  int _totalSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isPaused = false;
  String _taskType = 'learning';
  String _taskName = '';
  int _tomatoCount = 0;

  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  String get taskType => _taskType;
  String get taskName => _taskName;
  int get tomatoCount => _tomatoCount;

  double get progress => _totalSeconds > 0
      ? 1.0 - (_remainingSeconds / _totalSeconds)
      : 0.0;

  String get displayTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void setDuration(int minutes) {
    _totalSeconds = minutes * 60;
    _remainingSeconds = _totalSeconds;
    notifyListeners();
  }

  void setTaskInfo(String type, String name) {
    _taskType = type;
    _taskName = name;
    notifyListeners();
  }

  void start({int? minutes, String? type, String? name}) {
    if (minutes != null) setDuration(minutes);
    if (type != null) _taskType = type;
    if (name != null) _taskName = name;

    _isRunning = true;
    _isPaused = false;
    _currentSession = TimerSession(
      taskType: _taskType,
      taskName: _taskName,
      durationMinutes: _totalSeconds ~/ 60,
      sessionDate: todayStr(),
      startedAt: isoNow(),
    );
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _complete();
      }
    });
  }

  void pause() {
    _isPaused = true;
    _timer?.cancel();
    notifyListeners();
  }

  void resume() {
    _isPaused = false;
    _startTimer();
    notifyListeners();
  }

  void stop() {
    _isRunning = false;
    _isPaused = false;
    _timer?.cancel();
    if (_currentSession != null) {
      _currentSession = TimerSession(
        id: _currentSession!.id,
        taskType: _currentSession!.taskType,
        taskName: _currentSession!.taskName,
        durationMinutes: _totalSeconds ~/ 60,
        completed: 0,
        sessionDate: _currentSession!.sessionDate,
        startedAt: _currentSession!.startedAt,
        endedAt: isoNow(),
      );
      _saveSession();
    }
    _remainingSeconds = _totalSeconds;
    _currentSession = null;
    notifyListeners();
  }

  void reset() {
    _isRunning = false;
    _isPaused = false;
    _timer?.cancel();
    _remainingSeconds = _totalSeconds;
    _currentSession = null;
    notifyListeners();
  }

  void _complete() async {
    _isRunning = false;
    _timer?.cancel();
    _tomatoCount++;
    if (_currentSession != null) {
      _currentSession = TimerSession(
        taskType: _currentSession!.taskType,
        taskName: _currentSession!.taskName,
        durationMinutes: _totalSeconds ~/ 60,
        completed: 1,
        sessionDate: _currentSession!.sessionDate,
        startedAt: _currentSession!.startedAt,
        endedAt: isoNow(),
      );
      await _saveSession();
    }
    _remainingSeconds = _totalSeconds;
    notifyListeners();
  }

  Future<void> _saveSession() async {
    await DatabaseService().timerDao.insert(_currentSession!);
  }

  Future<void> loadTodayTomatoCount() async {
    _tomatoCount = await DatabaseService().timerDao.getCompletedCountByDate(todayStr());
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
