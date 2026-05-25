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
  List<DietRecord> _todayDiets = [];
  int _todayDietCal = 0;
  bool _loading = true;

  static const _mealTypes = ['早餐', '午餐', '晚餐', '加餐'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final date = todayStr();
    final s = DatabaseService();
    final diets = await s.dietDao.getByDate(date);
    final dietCal = await s.dietDao.getTotalCaloriesByDate(date);

    if (mounted) {
      setState(() {
        _todayDiets = diets;
        _todayDietCal = dietCal;
        _loading = false;
      });
    }
  }

  DietRecord? _getMeal(String type) {
    try {
      return _todayDiets.firstWhere((d) => d.mealType == type);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('饮食管理')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('总热量: $_todayDietCal kcal', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
                      builder: (_) => DietForm(mealType: _mealTypes[i], existing: _getMeal(_mealTypes[i])),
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
