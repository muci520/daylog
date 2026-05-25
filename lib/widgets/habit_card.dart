import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final int streak;
  final bool isCompletedToday;
  final VoidCallback onTap;
  final VoidCallback onCheckIn;

  const HabitCard({
    super.key,
    required this.habit,
    required this.streak,
    required this.isCompletedToday,
    required this.onTap,
    required this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _parseColor(habit.color);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(_getIcon(habit.icon), color: color, size: 24),
                  const Spacer(),
                  Row(children: [
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 2),
                    Text('$streak天', style: theme.textTheme.bodySmall),
                  ]),
                ],
              ),
              const SizedBox(height: 12),
              Text(habit.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onCheckIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: isCompletedToday ? color : null,
                  ),
                  icon: Icon(isCompletedToday ? Icons.check : Icons.add_circle_outline, size: 18),
                  label: Text(isCompletedToday ? '已打卡' : '打卡'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse('0xFF${hex.replaceFirst('#', '')}'));
    } catch (_) {
      return const Color(0xFF4CAF50);
    }
  }

  IconData _getIcon(String name) {
    const map = {
      'check': Icons.check,
      'book': Icons.book,
      'directions_run': Icons.directions_run,
      'self_improvement': Icons.self_improvement,
      'music_note': Icons.music_note,
      'water_drop': Icons.water_drop,
      'bedtime': Icons.bedtime,
      'code': Icons.code,
      'language': Icons.language,
      'favorite': Icons.favorite,
      'star': Icons.star,
    };
    return map[name] ?? Icons.check_circle;
  }
}
