import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../services/api_service.dart';
import '../../models/diet_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/photo_picker.dart';

class DietForm extends StatefulWidget {
  final String mealType;
  final DietRecord? existing;
  final String recordDate;
  const DietForm({super.key, required this.mealType, this.existing, this.recordDate = ''});

  @override
  State<DietForm> createState() => _DietFormState();
}

class _DietFormState extends State<DietForm> {
  final _foodCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mealType = '早餐';
  String _imagePath = '';
  late String _recordDate;

  bool get _isNew => widget.existing == null;

  static const _mealTypes = ['早餐', '午餐', '晚餐', '加餐'];

  static const _foodPresets = [
    ('米饭一碗', 200),
    ('面条一碗', 300),
    ('馒头一个', 220),
    ('鸡蛋一个', 70),
    ('牛奶一杯', 150),
    ('苹果一个', 80),
    ('香蕉一根', 100),
    ('青菜一份', 30),
    ('红烧肉一份', 400),
    ('鸡胸肉一份', 150),
    ('鱼一份', 200),
    ('炒蛋一份', 180),
    ('面包一片', 80),
    ('豆浆一杯', 60),
    ('粥一碗', 120),
    ('饺子10个', 350),
    ('汉堡一个', 500),
    ('沙拉一份', 150),
    ('咖啡一杯', 30),
    ('蛋糕一块', 350),
  ];

  @override
  void initState() {
    super.initState();
    _mealType = widget.mealType;
    _recordDate = widget.recordDate.isNotEmpty ? widget.recordDate : todayStr();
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

  bool _analyzing = false;

  void _onPhotoChanged(String path) async {
    setState(() => _imagePath = path);
    if (path.isEmpty) return;

    // Try cloud AI analysis first
    setState(() => _analyzing = true);
    final result = await ApiService().analyzeFood(path);
    setState(() => _analyzing = false);

    if (result != null && result.foodName.isNotEmpty && result.calories > 0) {
      _foodCtrl.text = result.foodName;
      _caloriesCtrl.text = result.calories.toString();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI识别: ${result.foodName} ≈ ${result.calories}kcal\n${result.detail}')),
        );
      }
    } else {
      // Fallback: show manual calorie picker
      if (_caloriesCtrl.text.isEmpty || _caloriesCtrl.text == '0') {
        _showCaloriePicker();
      }
    }
  }

  void _showCaloriePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text('选择食物估算热量', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: _foodPresets.length,
                itemBuilder: (_, i) {
                  final p = _foodPresets[i];
                  return ListTile(
                    leading: const Icon(Icons.restaurant),
                    title: Text(p.$1),
                    trailing: Text('${p.$2} kcal', style: Theme.of(context).textTheme.bodySmall),
                    onTap: () {
                      _foodCtrl.text = p.$1;
                      _caloriesCtrl.text = p.$2.toString();
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_recordDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _recordDate = formatDate(picked));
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
            PhotoPicker(
              imagePath: _imagePath.isNotEmpty ? _imagePath : null,
              onChanged: _onPhotoChanged,
              label: _analyzing ? 'AI 分析中...' : '拍照识别热量',
            ),
            if (_analyzing)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _caloriesCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '热量 (kcal)',
                hintText: '拍照后自动弹出选择',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.local_fire_department),
                suffixText: 'kcal',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.history),
                  tooltip: '填入上次热量',
                  onPressed: _autoFillCalories,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('日期'),
              subtitle: Text(_recordDate),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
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
