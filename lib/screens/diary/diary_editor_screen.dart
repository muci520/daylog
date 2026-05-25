import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/diary_entry.dart';
import '../../utils/date_utils.dart';
import '../../widgets/photo_picker.dart';

class DiaryEditorScreen extends StatefulWidget {
  final DiaryEntry? entry;
  const DiaryEditorScreen({super.key, this.entry});

  @override
  State<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends State<DiaryEditorScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String _mood = '';
  String _imagePath = '';
  bool _editing = false;

  bool get _isNew => widget.entry == null;

  static const _moods = ['😊', '😄', '😐', '😢', '😡', '🤩', '😴', '📖', '💪', '🎉'];

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _titleCtrl.text = widget.entry!.title;
      _contentCtrl.text = widget.entry!.content;
      _mood = widget.entry!.mood;
      _imagePath = widget.entry!.imagePath;
    } else {
      _editing = true;
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请至少填写标题或内容')));
      return;
    }

    final dao = DatabaseService().diaryDao;
    final now = isoNow();

    if (_isNew) {
      await dao.insert(DiaryEntry(
        title: title,
        content: content,
        mood: _mood,
        imagePath: _imagePath,
        createdAt: now,
        updatedAt: now,
      ));
    } else {
      await dao.update(widget.entry!.copyWith(
        title: title,
        content: content,
        mood: _mood,
        imagePath: _imagePath,
        updatedAt: now,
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
      await DatabaseService().diaryDao.delete(widget.entry!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = _isNew || _editing;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? '写日记' : '日记'),
        actions: [
          if (!_isNew && !_editing)
            IconButton(icon: const Icon(Icons.edit), tooltip: '编辑', onPressed: () => setState(() => _editing = true)),
          if (!_isNew)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: '删除', onPressed: _delete),
          if (canEdit)
            TextButton.icon(icon: const Icon(Icons.save), label: const Text('保存'), onPressed: _save),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood selector
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _moods.length,
                separatorBuilder: (_, __) => const SizedBox(width: 4),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: canEdit ? () => setState(() => _mood = _moods[i]) : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _mood == _moods[i] ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(_moods[i], style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Photo picker
            PhotoPicker(
              imagePath: _imagePath.isNotEmpty ? _imagePath : null,
              onChanged: (p) => setState(() => _imagePath = p),
            ),
            const SizedBox(height: 12),
            // Title
            TextField(
              controller: _titleCtrl,
              readOnly: !canEdit,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                hintText: '标题',
                border: InputBorder.none,
                filled: true,
                fillColor: Colors.transparent,
              ),
            ),
            const SizedBox(height: 8),
            // Created date
            if (widget.entry != null)
              Text(
                widget.entry!.createdAt.isNotEmpty ? '创建于 ${widget.entry!.createdAt}' : '',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            const SizedBox(height: 12),
            // Content
            TextField(
              controller: _contentCtrl,
              readOnly: !canEdit,
              maxLines: null,
              minLines: 15,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: canEdit ? '写点什么...' : '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: canEdit ? Colors.grey.shade300 : Colors.transparent),
                ),
                filled: true,
                fillColor: canEdit ? null : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }
}
