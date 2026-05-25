import 'package:flutter/material.dart';

class ContributionHeatmap extends StatelessWidget {
  final Map<String, int> dailyData;
  final int year;
  final int month;

  const ContributionHeatmap({
    super.key,
    required this.dailyData,
    required this.year,
    required this.month,
  });

  Color _getColor(int minutes) {
    if (minutes == 0) return Colors.grey.shade100;
    if (minutes < 30) return const Color(0xFFC8E6C9);
    if (minutes < 60) return const Color(0xFF81C784);
    if (minutes < 120) return const Color(0xFF4CAF50);
    return const Color(0xFF2E7D32);
  }

  @override
  Widget build(BuildContext context) {
    final daysInCurrentMonth = _daysInMonth(year, month);
    final firstDayOfWeek = DateTime(year, month, 1).weekday - 1;

    return Column(
      children: [
        // Day headers
        Row(
          children: [
            const SizedBox(width: 28),
            ...List.generate(7, (i) {
              const names = ['一', '二', '三', '四', '五', '六', '日'];
              return SizedBox(width: 36, child: Text(names[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)));
            }),
          ],
        ),
        const SizedBox(height: 4),
        // Grid rows
        ...List.generate(6, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 28, child: Text('${row + 1}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                ...List.generate(7, (col) {
                  final dayNum = row * 7 + col - firstDayOfWeek + 1;
                  if (dayNum < 1 || dayNum > daysInCurrentMonth) {
                    return const SizedBox(width: 36, height: 32);
                  }
                  final date = '$year-${month.toString().padLeft(2, '0')}-${dayNum.toString().padLeft(2, '0')}';
                  final minutes = dailyData[date] ?? 0;
                  return Container(
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: _getColor(minutes),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('少', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ...List.generate(5, (i) {
              final mins = [0, 15, 30, 60, 120][i];
              return Container(width: 16, height: 16, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: _getColor(mins), borderRadius: BorderRadius.circular(3)));
            }),
            const Text('多', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ],
    );
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }
}
