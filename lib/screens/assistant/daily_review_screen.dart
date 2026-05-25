import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/today_provider.dart';
import '../../providers/timer_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/ai_assistant.dart';
import '../../utils/export_utils.dart';
import '../../widgets/contribution_heatmap.dart';
import '../auth/profile_screen.dart';
import '../../widgets/empty_state.dart';
import '../../utils/date_utils.dart';
import '../timer/timer_screen.dart';

class DailyReviewScreen extends StatefulWidget {
  const DailyReviewScreen({super.key});

  @override
  State<DailyReviewScreen> createState() => _DailyReviewScreenState();
}

class _DailyReviewScreenState extends State<DailyReviewScreen> {
  DailyAnalysis? _analysis;
  bool _loading = true;
  int _heatmapYear = DateTime.now().year;
  int _heatmapMonth = DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    setState(() => _loading = true);
    context.read<TodayProvider>().refresh();
    final analysis = await AiAssistant().analyze(DateTime.now());
    if (mounted) {
      setState(() {
        _analysis = analysis;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = context.watch<TodayProvider>().summary;
    final timerProvider = context.watch<TimerProvider>();
    final theme = Theme.of(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('今日总览'),
        actions: [
          IconButton(
            icon: Consumer<AuthProvider>(
              builder: (_, auth, __) {
                final avatarPath = auth.user?.avatarUrl;
                final hasAvatar = avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync();
                return CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  backgroundImage: hasAvatar ? FileImage(File(avatarPath!)) : null,
                  child: !hasAvatar
                      ? Icon(Icons.person, size: 18, color: Theme.of(context).colorScheme.primary)
                      : null,
                );
              },
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'export') _handleExport();
              if (v == 'import') _handleImport();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'export', child: ListTile(leading: Icon(Icons.upload), title: Text('导出备份'), contentPadding: EdgeInsets.zero)),
              PopupMenuItem(value: 'import', child: ListTile(leading: Icon(Icons.download), title: Text('导入恢复'), contentPadding: EdgeInsets.zero)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
      onRefresh: _loadAnalysis,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Analysis card
            if (_analysis != null)
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('🤖 AI 每日分析', style: theme.textTheme.titleMedium),
                          const Spacer(),
                          ...List.generate(5, (i) => Icon(
                            i < _analysis!.score ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(_analysis!.summary, style: theme.textTheme.bodyLarge),
                      if (_analysis!.suggestions.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.tips_and_updates, size: 18, color: theme.colorScheme.primary),
                            const SizedBox(width: 6),
                            Expanded(child: Text(_analysis!.suggestions, style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Summary cards
            Row(
              children: [
                Expanded(child: _buildStatCard(theme, '📚 学习时长', '${(today.learningMinutes / 60).toStringAsFixed(1)}h', Icons.school)),
                const SizedBox(width: 8),
                Expanded(child: _buildStatCard(theme, '✅ 习惯', '${today.habitCompleted}/${today.habitTotal}', Icons.check_circle)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildStatCard(theme, '🍱 饮食', '${today.dietCalories}kcal', Icons.restaurant)),
                const SizedBox(width: 8),
                Expanded(child: _buildStatCard(theme, '🍅 番茄', '${today.tomatoCount}个', Icons.timer)),
              ],
            ),
            const SizedBox(height: 8),

            // Timer quick start
            if (timerProvider.isRunning) ...[
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TimerScreen())),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('计时器运行中', style: theme.textTheme.titleSmall),
                              Text('${timerProvider.taskName.isNotEmpty ? timerProvider.taskName : "专注"} — ${timerProvider.displayTime}', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TimerScreen())),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('开始专注'),
                ),
              ),
            const SizedBox(height: 20),

            // Monthly heatmap
            Text('📊 本月学习热力图', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _buildMonthSelector(),
            const SizedBox(height: 12),
            FutureBuilder<Map<String, int>>(
              future: context.read<TodayProvider>().getMonthlyLearningMinutes(_heatmapYear, _heatmapMonth),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator()));
                if (snapshot.data!.isEmpty) return const EmptyState(message: '本月还没有学习记录');
                return ContributionHeatmap(
                  dailyData: snapshot.data!,
                  year: _heatmapYear,
                  month: _heatmapMonth,
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      ),
    );
  }

  Future<void> _handleExport() async {
    try {
      final json = await ExportUtils.exportToJson();
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/life_tracker_backup_${todayStr()}.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: '学习&日常记录备份 - $todayStr()');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('导出成功')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('导出失败: $e')));
    }
  }

  Future<void> _handleImport() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('导入数据'),
        content: const Text('导入将覆盖当前所有数据，确定继续吗？\n\n请确保已选择.json备份文件。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('确定')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请通过文件管理器打开备份.json文件，复制全部内容后粘贴到此处')),
      );
      final ctrl = TextEditingController();
      final result = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('粘贴备份内容'),
          content: TextField(controller: ctrl, maxLines: 8, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '粘贴JSON内容...')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('取消')),
            TextButton(onPressed: () => Navigator.pop(c, ctrl.text), child: const Text('导入')),
          ],
        ),
      );
      if (result != null && result.isNotEmpty) {
        final count = await ExportUtils.importFromJson(result);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('导入成功！共恢复 $count 条记录')));
          _loadAnalysis();
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('导入失败: $e')));
    }
  }

  Widget _buildStatCard(ThemeData theme, String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 28, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(value, style: theme.textTheme.titleLarge),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              if (_heatmapMonth == 1) { _heatmapMonth = 12; _heatmapYear--; }
              else _heatmapMonth--;
            });
          },
        ),
        Text(monthYearLabel(_heatmapYear, _heatmapMonth), style: Theme.of(context).textTheme.titleSmall),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            final now = DateTime.now();
            final isCurrent = _heatmapYear == now.year && _heatmapMonth == now.month;
            if (!isCurrent) {
              setState(() {
                if (_heatmapMonth == 12) { _heatmapMonth = 1; _heatmapYear++; }
                else _heatmapMonth++;
              });
            }
          },
        ),
      ],
    );
  }
}
