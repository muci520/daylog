import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../widgets/contribution_heatmap.dart';

class MonthlyHeatmapScreen extends StatefulWidget {
  const MonthlyHeatmapScreen({super.key});

  @override
  State<MonthlyHeatmapScreen> createState() => _MonthlyHeatmapScreenState();
}

class _MonthlyHeatmapScreenState extends State<MonthlyHeatmapScreen> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('月度学习热力图')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Year selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => setState(() => _year--),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('$_year年', style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  onPressed: _year < DateTime.now().year ? () => setState(() => _year++) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 12 months
            ...List.generate(12, (i) {
              final month = i + 1;
              final isFuture = _year == DateTime.now().year && month > DateTime.now().month;

              return FutureBuilder<Map<String, int>>(
                future: _loadMonth(month),
                builder: (context, snapshot) {
                  final data = snapshot.data ?? {};

                  return Opacity(
                    opacity: isFuture ? 0.3 : 1.0,
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${month}月', style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 100,
                              child: ContributionHeatmap(
                                dailyData: data,
                                year: _year,
                                month: month,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Future<Map<String, int>> _loadMonth(int month) async {
    final dao = DatabaseService().learningDao;
    return await dao.getDailyMinutesForMonth(_year, month);
  }
}
