import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/timer_provider.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  static const _presetDurations = [5, 15, 25, 30, 45, 60];
  static const _taskTypes = [
    ('learning', '学习', Icons.school),
    ('custom', '自定义', Icons.edit),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<TimerProvider>(
      builder: (context, timer, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('专注计时器')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Timer circle
                SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: CircularProgressIndicator(
                          value: timer.isRunning ? timer.progress : 0,
                          strokeWidth: 12,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timer.displayTime,
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w300,
                              fontSize: 48,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            timer.taskName.isNotEmpty ? timer.taskName : '专注',
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Controls
                if (!timer.isRunning) ...[
                  // Duration presets
                  Text('选择时长', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presetDurations.map((m) {
                      final isSelected = timer.totalSeconds == m * 60;
                      return ChoiceChip(
                        label: Text('$m min'),
                        selected: isSelected,
                        onSelected: (_) => timer.setDuration(m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Custom duration
                  Row(
                    children: [
                      Expanded(
                        child: _customDurationField(context, timer),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Task type
                  Text('关联任务（选填）', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: _taskTypes.map((t) => ButtonSegment(
                      value: t.$1,
                      label: Text(t.$2),
                      icon: Icon(t.$3),
                    )).toList(),
                    selected: {timer.taskType},
                    onSelectionChanged: (v) {
                      timer.setTaskInfo(v.first, timer.taskName);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Task name input
                  TextField(
                    decoration: const InputDecoration(
                      hintText: '任务名称（如：算法导论）',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => timer.setTaskInfo(timer.taskType, v),
                  ),
                  const SizedBox(height: 32),

                  // Start button
                  SizedBox(
                    width: 120,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () => timer.start(),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 28),
                      label: const Text('开始', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ] else ...[
                  // Running controls
                  SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (timer.isPaused)
                          _controlButton(Icons.play_arrow, '继续', () => timer.resume(), colorScheme.primary)
                        else
                          _controlButton(Icons.pause, '暂停', () => timer.pause(), Colors.orange),
                        const SizedBox(width: 24),
                        _controlButton(Icons.stop, '结束', () => timer.stop(), Colors.red),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 32),
                const Divider(),

                // Tomato counter
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('今日番茄:', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      ...List.generate(timer.tomatoCount > 20 ? 20 : timer.tomatoCount, (i) => const Text('🍅', style: TextStyle(fontSize: 20))),
                      if (timer.tomatoCount > 20) Text('+${timer.tomatoCount - 20}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ),
                Text('共 ${timer.tomatoCount} 个番茄', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _controlButton(IconData icon, String label, VoidCallback onTap, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, size: 32, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: color, fontSize: 13)),
      ],
    );
  }

  Widget _customDurationField(BuildContext context, TimerProvider timer) {
    final ctrl = TextEditingController(text: '${timer.totalSeconds ~/ 60}');
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: '自定义时长（分钟）',
        border: OutlineInputBorder(),
        suffixText: '分钟',
      ),
      onSubmitted: (v) {
        final m = int.tryParse(v);
        if (m != null && m > 0) timer.setDuration(m);
      },
    );
  }
}
