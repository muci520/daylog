import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/habit.dart';
import '../../utils/date_utils.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  int _streak = 0;
  Map<String, bool> _monthCompletions = {};
  int _displayYear = DateTime.now().year;
  int _displayMonth = DateTime.now().month;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = DatabaseService().habitDao;

    final streak = await dao.getCurrentStreak(widget.habit.id!);
    final completions = await dao.getCompletionMap(widget.habit.id!, _displayYear, _displayMonth);

    if (mounted) {
      setState(() {
        _streak = streak;
        _monthCompletions = completions;
        _loading = false;
      });
    }
  }

  void _prevMonth() {
    setState(() {
      if (_displayMonth == 1) { _displayMonth = 12; _displayYear--; }
      else _displayMonth--;
      _loading = true;
    });
    _load();
  }

  void _nextMonth() {
    final now = DateTime.now();
    if (_displayYear == now.year && _displayMonth == now.month) return;
    setState(() {
      if (_displayMonth == 12) { _displayMonth = 1; _displayYear++; }
      else _displayMonth++;
      _loading = true;
    });
    _load();
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse('0xFF${hex.replaceFirst('#', '')}'));
    } catch (_) {
      return const Color(0xFF4CAF50);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _parseColor(widget.habit.color);
    final daysThisMonth = daysInMonth(_displayYear, _displayMonth);
    final firstWeekday = DateTime(_displayYear, _displayMonth, 1).weekday - 1;

    return Scaffold(
      appBar: AppBar(title: Text(widget.habit.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Streak
                  Card(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 8),
                          Text('$_streak', style: theme.textTheme.displaySmall),
                          Text('连续打卡天数', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Month navigator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(onPressed: _prevMonth, icon: const Icon(Icons.chevron_left)),
                      Text(monthYearLabel(_displayYear, _displayMonth), style: theme.textTheme.titleMedium),
                      IconButton(
                        onPressed: _nextMonth,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Calendar grid
                  SizedBox(
                    height: 300,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
                      itemCount: 42,
                      itemBuilder: (_, index) {
                        final day = index - firstWeekday + 1;
                        if (day < 1 || day > daysThisMonth) return const SizedBox();

                        final date = '$_displayYear-${_displayMonth.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                        final completed = _monthCompletions[date] ?? false;

                        return Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: completed ? color : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text('$day', style: TextStyle(
                            fontSize: 12,
                            color: completed ? Colors.white : Colors.grey.shade600,
                          )),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Legend
                  Text('绿色 = 已打卡 | 灰色 = 未打卡', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
      );
  }
}
