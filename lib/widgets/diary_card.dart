import 'dart:io';
import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../utils/date_utils.dart';

class DiaryCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const DiaryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dt = DateTime.tryParse(entry.createdAt) ?? DateTime.now();

    return Dismissible(
      key: Key(entry.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('确认删除'),
          content: const Text('删除后无法恢复'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('删除', style: TextStyle(color: Colors.red))),
          ],
        ),
      ).then((v) => v == true),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${friendlyDate(dt)} ${weekDayName(dt)}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    const Spacer(),
                    if (entry.mood.isNotEmpty) Text(entry.mood, style: const TextStyle(fontSize: 20)),
                  ],
                ),
                const SizedBox(height: 8),
                if (entry.imagePath.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(entry.imagePath), height: 120, width: double.infinity, fit: BoxFit.cover),
                    ),
                  ),
                Text(entry.title.isNotEmpty ? entry.title : '无标题', style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (entry.content.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(entry.content, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
