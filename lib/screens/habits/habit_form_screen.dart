import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/habit.dart';
import '../../utils/date_utils.dart';

class HabitFormScreen extends StatefulWidget {
  final Habit? habit;
  const HabitFormScreen({super.key, this.habit});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _color = '#4CAF50';
  String _icon = 'check';

  bool get _isNew => widget.habit == null;

  static const _icons = {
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

  static const _colors = ['#4CAF50', '#2196F3', '#FF9800', '#E91E63', '#9C27B0', '#00BCD4', '#FF5722', '#795548'];

  @override
  void initState() {
    super.initState();
    if (widget.habit != null) {
      _nameCtrl.text = widget.habit!.name;
      _descCtrl.text = widget.habit!.description;
      _color = widget.habit!.color;
      _icon = widget.habit!.icon;
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入习惯名称')));
      return;
    }

    final dao = DatabaseService().habitDao;

    if (_isNew) {
      await dao.insert(Habit(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        color: _color,
        icon: _icon,
        createdAt: isoNow(),
      ));
    } else {
      await dao.update(widget.habit!.copyWith(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        color: _color,
        icon: _icon,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '新建习惯' : '编辑习惯')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: '习惯名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: '描述（选填）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text('选择图标', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _icons.entries.map((e) => GestureDetector(
                onTap: () => setState(() => _icon = e.key),
                child: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: _icon == e.key ? Theme.of(context).colorScheme.primaryContainer : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(e.value, color: _icon == e.key ? Theme.of(context).colorScheme.primary : Colors.grey),
                ),
              )).toList(),
            ),
            const SizedBox(height: 24),
            Text('选择颜色', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colors.map((c) => GestureDetector(
                onTap: () => setState(() => _color = c),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Color(int.parse('0xFF${c.replaceFirst('#', '')}')),
                    borderRadius: BorderRadius.circular(20),
                    border: _color == c ? Border.all(color: Colors.black, width: 3) : null,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('保存')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }
}
