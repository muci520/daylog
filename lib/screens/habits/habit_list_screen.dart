import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/habit.dart';
import '../../utils/date_utils.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/empty_state.dart';
import 'habit_form_screen.dart';
import 'habit_detail_screen.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  List<Habit> _habits = [];
  Map<int, int> _streaks = {};
  Map<int, bool> _completions = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = DatabaseService().habitDao;

    final habits = await dao.getActive();
    final date = todayStr();

    // Batch queries to avoid N+1
    final streaks = await dao.batchGetStreaks(habits);
    final completions = await dao.batchGetCompletions(habits, date);

    if (mounted) {
      setState(() {
        _habits = habits;
        _streaks = streaks;
        _completions = completions;
        _loading = false;
      });
    }
  }

  Future<void> _toggleCheckIn(int habitId) async {
    await DatabaseService().habitDao.toggleLog(habitId, todayStr());
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('习惯打卡')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _habits.isEmpty
              ? const EmptyState(message: '还没有习惯，点击右下角开始吧', icon: Icons.emoji_events)
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _habits.length,
                  itemBuilder: (_, i) {
                    final h = _habits[i];
                    return HabitCard(
                      habit: h,
                      streak: _streaks[h.id] ?? 0,
                      isCompletedToday: _completions[h.id] ?? false,
                      onTap: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => HabitDetailScreen(habit: h)));
                        _load();
                      },
                      onCheckIn: () => _toggleCheckIn(h.id!),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const HabitFormScreen()));
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('新建习惯'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
