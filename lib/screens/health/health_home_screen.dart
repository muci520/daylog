import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/diet_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/diet_card.dart';
import 'diet_form.dart';

class HealthHomeScreen extends StatefulWidget {
  const HealthHomeScreen({super.key});

  @override
  State<HealthHomeScreen> createState() => _HealthHomeScreenState();
}

class _HealthHomeScreenState extends State<HealthHomeScreen> {
  DateTime _selectedDate = DateTime.now();
  List<DietRecord> _diets = [];
  int _totalCal = 0;
  bool _loading = true;

  static const _mealTypes = ['早餐', '午餐', '晚餐', '加餐'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final date = formatDate(_selectedDate);
    final s = DatabaseService();
    final diets = await s.dietDao.getByDate(date);
    final dietCal = await s.dietDao.getTotalCaloriesByDate(date);
    if (mounted) {
      setState(() {
        _diets = diets;
        _totalCal = dietCal;
        _loading = false;
      });
    }
  }

  void _changeDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
    _load();
  }

  DietRecord? _getMeal(String type) {
    try {
      return _diets.firstWhere((d) => d.mealType == type);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('饮食管理')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(onPressed: () => _changeDate(-1), icon: const Icon(Icons.chevron_left)),
                        Text(
                          '${friendlyDate(_selectedDate)} ${weekDayName(_selectedDate)}  ${formatDate(_selectedDate)}',
                          style: theme.textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: _selectedDate.day == DateTime.now().day ? null : () => _changeDate(1),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Calories summary
                    SizedBox(
                      width: double.infinity,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text('总热量: $_totalCal kcal', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Meal cards
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 2.2,
                      ),
                      itemCount: 4,
                      itemBuilder: (_, i) => DietCard(
                        mealType: _mealTypes[i],
                        record: _getMeal(_mealTypes[i]),
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(
                            builder: (_) => DietForm(
                              mealType: _mealTypes[i],
                              existing: _getMeal(_mealTypes[i]),
                              recordDate: formatDate(_selectedDate),
                            ),
                          ));
                          _load();
                        },
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }
}
