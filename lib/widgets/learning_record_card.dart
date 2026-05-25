import 'dart:io';
import 'package:flutter/material.dart';
import '../models/learning_record.dart';

class LearningRecordCard extends StatelessWidget {
  final LearningRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const LearningRecordCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = record.durationMinutes ~/ 60;
    final mins = record.durationMinutes % 60;
    final durationText = hours > 0 ? '${hours}h${mins > 0 ? ' ${mins}min' : ''}' : '${mins}min';

    return Dismissible(
      key: Key(record.id.toString()),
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
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: record.completed == 1 ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    record.completed == 1 ? Icons.check_circle : Icons.pending,
                    color: record.completed == 1 ? Colors.green : Colors.orange,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.subject, style: theme.textTheme.titleMedium),
                      if (record.goal.isNotEmpty)
                        Text(record.goal, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (record.imagePath.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(File(record.imagePath), width: 40, height: 40, fit: BoxFit.cover),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(durationText, style: theme.textTheme.titleMedium),
                    Text(record.completed == 1 ? '已完成' : '未完成', style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
