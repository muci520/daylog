import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/learning_record.dart';
import '../../utils/date_utils.dart';
import '../../widgets/photo_picker.dart';

class LearningForm extends StatefulWidget {
  final LearningRecord? record;
  const LearningForm({super.key, this.record});

  @override
  State<LearningForm> createState() => _LearningFormState();
}

class _LearningFormState extends State<LearningForm> {
  final _subjectCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _imagePath = '';
  int _completed = 0;
  String _recordDate = todayStr();
  List<String> _existingSubjects = [];
  bool get _isNew => widget.record == null;

  @override
  void initState() {
    super.initState();
    if (widget.record != null) {
      _subjectCtrl.text = widget.record!.subject;
      _durationCtrl.text = widget.record!.durationMinutes.toString();
      _goalCtrl.text = widget.record!.goal;
      _notesCtrl.text = widget.record!.notes;
      _imagePath = widget.record!.imagePath;
      _completed = widget.record!.completed;
      _recordDate = widget.record!.recordDate;
    }
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final dao = DatabaseService().learningDao;
    final subjects = await dao.getAllSubjects();
    if (mounted) setState(() => _existingSubjects = subjects);
  }

  Future<void> _save() async {
    if (_subjectCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入科目名称')));
      return;
    }
    final duration = int.tryParse(_durationCtrl.text.trim());
    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入有效的学习时长（分钟）')));
      return;
    }

    final dao = DatabaseService().learningDao;

    if (_isNew) {
      await dao.insert(LearningRecord(
        subject: _subjectCtrl.text.trim(),
        durationMinutes: duration,
        goal: _goalCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        imagePath: _imagePath,
        completed: _completed,
        recordDate: _recordDate,
        createdAt: isoNow(),
      ));
    } else {
      await dao.update(widget.record!.copyWith(
        subject: _subjectCtrl.text.trim(),
        durationMinutes: duration,
        goal: _goalCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        imagePath: _imagePath,
        completed: _completed,
        recordDate: _recordDate,
      ));
    }
    if (mounted) Navigator.pop(context);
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
    if (confirmed == true) {
      await DatabaseService().learningDao.delete(widget.record!.id!);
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
        title: Text(_isNew ? '添加学习记录' : '编辑学习记录'),
        actions: [
          if (!_isNew)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
          TextButton.icon(icon: const Icon(Icons.save), label: const Text('保存'), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subject with autocomplete
            Autocomplete<String>(
              optionsBuilder: (value) {
                if (value.text.isEmpty) return _existingSubjects;
                return _existingSubjects.where((s) => s.contains(value.text));
              },
              onSelected: (v) => _subjectCtrl.text = v,
              fieldViewBuilder: (_, controller, focusNode, onSubmit) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onSubmitted: (_) => onSubmit(),
                  decoration: const InputDecoration(
                    labelText: '科目名称',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.book),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Duration
            TextField(
              controller: _durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '学习时长（分钟）',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timer),
                suffixText: '分钟',
              ),
            ),
            const SizedBox(height: 16),
            // Goal
            TextField(
              controller: _goalCtrl,
              decoration: const InputDecoration(
                labelText: '学习目标（选填）',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
            ),
            const SizedBox(height: 16),
            // Notes
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '笔记（选填）',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 16),
            // Photo picker
            PhotoPicker(
              imagePath: _imagePath.isNotEmpty ? _imagePath : null,
              onChanged: (p) => setState(() => _imagePath = p),
            ),
            const SizedBox(height: 16),
            // Date picker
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
            // Completed switch
            SwitchListTile(
              value: _completed == 1,
              onChanged: (v) => setState(() => _completed = v ? 1 : 0),
              title: const Text('目标已完成'),
              secondary: Icon(_completed == 1 ? Icons.check_circle : Icons.radio_button_unchecked, color: _completed == 1 ? Colors.green : Colors.grey),
            ),
            const SizedBox(height: 24),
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
    _subjectCtrl.dispose();
    _durationCtrl.dispose();
    _goalCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }
}
