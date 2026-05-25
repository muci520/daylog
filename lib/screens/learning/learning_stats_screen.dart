import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/database_service.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state.dart';
import 'monthly_heatmap_screen.dart';

class LearningStatsScreen extends StatefulWidget {
  const LearningStatsScreen({super.key});

  @override
  State<LearningStatsScreen> createState() => _LearningStatsScreenState();
}

class _LearningStatsScreenState extends State<LearningStatsScreen> {
  String _range = 'week'; // 'week' or 'month'
  List<Map<String, dynamic>> _subjectData = [];
  Map<String, int> _completionStats = {};
  int _totalMinutes = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final now = DateTime.now();
    final startDate = _range == 'week' ? startOfWeek(now) : startOfMonth(now);
    final endDate = _range == 'week' ? endOfWeek(now) : endOfMonth(now);

    final dao = DatabaseService().learningDao;

    final startStr = formatDate(startDate);
    final endStr = formatDate(endDate);

    final subjectData = await dao.getGroupedBySubject(startStr, endStr);
    final stats = await dao.getCompletionStats(startStr, endStr);
    final total = await dao.getTotalMinutesByDateRange(startStr, endStr);

    if (mounted) {
      setState(() {
        _subjectData = subjectData;
        _completionStats = stats;
        _totalMinutes = total;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = _totalMinutes ~/ 60;
    final mins = _totalMinutes % 60;

    if (_loading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Range toggle
          Center(
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'week', label: Text('本周')),
                ButtonSegment(value: 'month', label: Text('本月')),
              ],
              selected: {_range},
              onSelectionChanged: (v) { _range = v.first; _load(); },
            ),
          ),
          const SizedBox(height: 16),

          // Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(theme, '总时长', '${hours}h ${mins}min', Icons.timer),
                  _buildSummaryItem(theme, '完成率', _completionStats['total'] == 0 ? 'N/A' : '${(_completionStats['done']! / _completionStats['total']! * 100).toStringAsFixed(0)}%', Icons.check_circle),
                  _buildSummaryItem(theme, '科目数', '${_subjectData.length}', Icons.book),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Bar chart
          Text('各科目学习时长', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (_subjectData.isEmpty)
            const EmptyState(message: '暂无数据')
          else
            SizedBox(
              height: _subjectData.length * 52.0,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _subjectData.map((e) => (e['total'] as num).toDouble()).reduce((a, b) => a > b ? a : b) * 1.3,
                  barGroups: _subjectData.asMap().entries.map((entry) {
                    final i = entry.key;
                    final data = entry.value;
                    return BarChartGroupData(
                      x: i,
                      barRods: [BarChartRodData(
                        toY: (data['total'] as num).toDouble(),
                        color: theme.colorScheme.primary,
                        width: 28,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      )],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}min', style: const TextStyle(fontSize: 11)),
                    )),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= _subjectData.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_subjectData[i]['subject'] as String, style: const TextStyle(fontSize: 11), maxLines: 1),
                        );
                      },
                    )),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          const SizedBox(height: 20),

          // Pie chart for completion
          if (_completionStats['total'] != null && _completionStats['total']! > 0) ...[
            Text('完成情况', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      value: _completionStats['done']!.toDouble(),
                      title: '${_completionStats['done']}',
                      color: Colors.green,
                      titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    PieChartSectionData(
                      value: (_completionStats['total']! - _completionStats['done']!).toDouble(),
                      title: '${_completionStats['total']! - _completionStats['done']!}',
                      color: Colors.grey.shade300,
                      titleStyle: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 12, height: 12, color: Colors.green),
                  const SizedBox(width: 4),
                  const Text('已完成', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 16),
                  Container(width: 12, height: 12, color: Colors.grey),
                  const SizedBox(width: 4),
                  const Text('未完成', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          // Heatmap entry
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MonthlyHeatmapScreen())),
              icon: const Icon(Icons.grid_on),
              label: const Text('查看月度学习热力图'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(ThemeData theme, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(value, style: theme.textTheme.titleLarge),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
