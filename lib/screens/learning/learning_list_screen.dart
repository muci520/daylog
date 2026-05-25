import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/learning_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/learning_record_card.dart';
import '../../widgets/empty_state.dart';
import '../timer/timer_screen.dart';
import 'learning_form.dart';
import 'learning_stats_screen.dart';
class LearningListScreen extends StatefulWidget {
  const LearningListScreen({super.key});

  @override
  State<LearningListScreen> createState() => _LearningListScreenState();
}

class _LearningListScreenState extends State<LearningListScreen> {
  DateTime _selectedDate = DateTime.now();
  List<LearningRecord> _records = [];
  bool _loading = true;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _loading = true);
    final dao = DatabaseService().learningDao;
    final records = await dao.getByDate(formatDate(_selectedDate));
    if (mounted) setState(() { _records = records; _loading = false; });
  }

  Future<void> _deleteRecord(int id) async {
    await DatabaseService().learningDao.delete(id);
    _loadRecords();
  }

  void _changeDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
    _loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('学习追踪'),
        actions: [
          IconButton(
            icon: const Icon(Icons.timer),
            tooltip: '专注计时',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TimerScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab toggle
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('学习记录'), icon: Icon(Icons.list_alt)),
                ButtonSegment(value: 1, label: Text('统计图表'), icon: Icon(Icons.bar_chart)),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (v) => setState(() => _tabIndex = v.first),
            ),
          ),
          if (_tabIndex == 0) ...[
            // Date selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(onPressed: () => _changeDate(-1), icon: const Icon(Icons.chevron_left)),
                  Text(
                    '${friendlyDate(_selectedDate)} ${weekDayName(_selectedDate)} (${formatDate(_selectedDate)})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    onPressed: _selectedDate.day == DateTime.now().day ? null : () => _changeDate(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _records.isEmpty
                      ? const EmptyState(message: '今天还没有学习记录', icon: Icons.school)
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: _records.length,
                          itemBuilder: (_, i) => LearningRecordCard(
                            record: _records[i],
                            onTap: () async {
                              await Navigator.push(context, MaterialPageRoute(
                                builder: (_) => LearningForm(record: _records[i]),
                              ));
                              _loadRecords();
                            },
                            onDelete: () => _deleteRecord(_records[i].id!),
                          ),
                        ),
            ),
          ] else ...[
            Expanded(child: LearningStatsScreen()),
          ],
        ],
      ),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => LearningForm()));
                _loadRecords();
              },
              icon: const Icon(Icons.add),
              label: const Text('添加记录'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
