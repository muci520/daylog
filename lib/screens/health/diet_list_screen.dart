import 'dart:io';
import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/diet_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state.dart';
import 'diet_form.dart';

class DietListScreen extends StatefulWidget {
  const DietListScreen({super.key});

  @override
  State<DietListScreen> createState() => _DietListScreenState();
}

class _DietListScreenState extends State<DietListScreen> {
  List<DietRecord> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = DatabaseService().dietDao;
    final records = await dao.getByDate(todayStr());
    if (mounted) setState(() { _records = records; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalCal = _records.fold<int>(0, (s, r) => s + r.calories);

    return Scaffold(
      appBar: AppBar(title: const Text('今日饮食记录')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat(theme, '${_records.length}餐', '记录', Icons.restaurant),
                        _buildStat(theme, '${totalCal}', 'kcal', Icons.local_fire_department),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _records.isEmpty
                      ? const EmptyState(message: '今天还没有饮食记录', icon: Icons.restaurant)
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: _records.length,
                          itemBuilder: (_, i) {
                            final r = _records[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              child: InkWell(
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => DietForm(mealType: r.mealType, existing: r),
                                  ));
                                  _load();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          _mealIcon(r.mealType),
                                          const SizedBox(width: 8),
                                          Text(r.mealType, style: Theme.of(context).textTheme.titleSmall),
                                          const Spacer(),
                                          Text('${r.calories}kcal', style: Theme.of(context).textTheme.bodySmall),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.chevron_right, size: 20),
                                        ],
                                      ),
                                      if (r.imagePath.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.file(File('${r.imagePath}'), height: 100, width: double.infinity, fit: BoxFit.cover),
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(r.foodContent, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStat(ThemeData theme, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleLarge),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _mealIcon(String type) {
    const map = {
      '早餐': Icons.wb_sunny,
      '午餐': Icons.wb_cloudy,
      '晚餐': Icons.nightlight_round,
      '加餐': Icons.cookie,
    };
    return Icon(map[type] ?? Icons.restaurant, size: 28);
  }
}
