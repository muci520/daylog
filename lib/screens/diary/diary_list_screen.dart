import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/diary_entry.dart';
import '../../widgets/diary_card.dart';
import '../../widgets/empty_state.dart';
import 'diary_editor_screen.dart';

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({super.key});

  @override
  State<DiaryListScreen> createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  final _searchCtrl = TextEditingController();
  List<DiaryEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final dao = DatabaseService().diaryDao;
    final entries = _searchCtrl.text.isEmpty
        ? await dao.getAll()
        : await dao.search(_searchCtrl.text);
    if (mounted) setState(() { _entries = entries; _loading = false; });
  }

  Future<void> _deleteEntry(int id) async {
    await DatabaseService().diaryDao.delete(id);
    _loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('日记本')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: '搜索日记...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchCtrl.clear(); _loadEntries(); })
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
              ),
              onChanged: (_) => _loadEntries(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? const EmptyState(message: '还没有日记，点击右下角开始写吧', icon: Icons.edit_note)
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemCount: _entries.length,
                        itemBuilder: (_, i) => DiaryCard(
                          entry: _entries[i],
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(
                              builder: (_) => DiaryEditorScreen(entry: _entries[i]),
                            ));
                            _loadEntries();
                          },
                          onDelete: () => _deleteEntry(_entries[i].id!),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const DiaryEditorScreen()));
          _loadEntries();
        },
        icon: const Icon(Icons.add),
        label: const Text('写日记'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}
