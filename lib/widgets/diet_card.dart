import 'dart:io';
import 'package:flutter/material.dart';
import '../models/diet_record.dart';

class DietCard extends StatelessWidget {
  final DietRecord? record;
  final String mealType;
  final VoidCallback onTap;

  const DietCard({
    super.key,
    required this.mealType,
    this.record,
    required this.onTap,
  });

  IconData _mealIcon(String type) {
    const map = {
      '早餐': Icons.wb_sunny,
      '午餐': Icons.wb_cloudy,
      '晚餐': Icons.nightlight_round,
      '加餐': Icons.cookie,
    };
    return map[type] ?? Icons.restaurant;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = record != null;

    return Card(
      color: hasData ? theme.colorScheme.primaryContainer.withOpacity(0.3) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_mealIcon(mealType), size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(mealType, style: theme.textTheme.titleSmall),
                  const Spacer(),
                  if (hasData)
                    Text('${record!.calories}kcal', style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 6),
              if (hasData && record!.imagePath.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(File(record!.imagePath), height: 80, width: double.infinity, fit: BoxFit.cover),
                  ),
                ),
              Text(
                hasData ? record!.foodContent : '点击添加',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: hasData ? null : Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
