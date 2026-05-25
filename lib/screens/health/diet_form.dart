import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/diet_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/photo_picker.dart';

class DietForm extends StatefulWidget {
  final String mealType;
  final DietRecord? existing;
  const DietForm({super.key, required this.mealType, this.existing});

  @override
  State<DietForm> createState() => _DietFormState();
}

class _DietFormState extends State<DietForm> {
  final _foodCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mealType = '早餐';
  String _imagePath = '';
  String _recordDate = todayStr();

  bool get _isNew => widget.existing == null;

  static const _mealTypes = ['早餐', '午餐', '晚餐', '加餐'];

  @override
  void initState() {
    super.initState();
    _mealType = widget.mealType;
    if (widget.existing != null) {
      _foodCtrl.text = widget.existing!.foodContent;
      _caloriesCtrl.text = widget.existing!.calories.toString();
      _notesCtrl.text = widget.existing!.notes;
      _imagePath = widget.existing!.imagePath;
      _recordDate = widget.existing!.recordDate;
    }
  }

  Future<void> _save() async {
    if (_foodCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入食物内容')));
      return;
    }

    final dao = DatabaseService().dietDao;
    final calories = int.tryParse(_caloriesCtrl.text.trim()) ?? 0;

    if (_isNew) {
      await dao.insert(DietRecord(
        mealType: _mealType,
        foodContent: _foodCtrl.text.trim(),
        calories: calories,
        imagePath: _imagePath,
        notes: _notesCtrl.text.trim(),
        recordDate: _recordDate,
        createdAt: isoNow(),
      ));
    } else {
      await dao.update(widget.existing!.copyWith(
        mealType: _mealType,
        foodContent: _foodCtrl.text.trim(),
        calories: calories,
        imagePath: _imagePath,
        notes: _notesCtrl.text.trim(),
        recordDate: _recordDate,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _autoFillCalories() async {
    final dao = DatabaseService().dietDao;
    final last = await dao.getLastForMealType(_mealType);
    if (last != null && last.calories > 0 && mounted) {
      _caloriesCtrl.text = last.calories.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已自动填入上次$_mealType的热量：${last.calories} kcal')),
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后无法恢复'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('删除', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true && widget.existing != null) {
      await DatabaseService().dietDao.delete(widget.existing!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_isNew ? '添加' : '编辑'}$_mealType'),
        actions: [
          if (!_isNew) IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
          TextButton.icon(icon: const Icon(Icons.save), label: const Text('保存'), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<String>(
              segments: _mealTypes.map((t) => ButtonSegment(value: t, label: Text(t))).toList(),
              selected: {_mealType},
              onSelectionChanged: (v) => setState(() => _mealType = v.first),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _foodCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '食物内容',
                hintText: '例：米饭一碗、青菜炒肉、鸡蛋汤',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.restaurant),
              ),
            ),
            const SizedBox(height: 16),
            // Photo picker
            PhotoPicker(
              imagePath: _imagePath.isNotEmpty ? _imagePath : null,
              onChanged: (p) {
                setState(() => _imagePath = p);
                if (p.isNotEmpty && _caloriesCtrl.text == '0') {
                  _autoFillCalories();
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _caloriesCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '热量 (kcal)（选填）',
                hintText: '估算即可',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.local_fire_department),
                suffixText: 'kcal',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: '备注（选填）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: const Text('保存'))),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _foodCtrl.dispose();
    _caloriesCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }
}
