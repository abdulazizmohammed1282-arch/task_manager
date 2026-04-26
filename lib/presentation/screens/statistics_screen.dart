// ============================================================
// statistics_screen.dart
// شاشة الإحصائيات والتقارير
// ============================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../widgets/stat_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإحصائيات'),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          final stats = provider.statistics;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // بطاقات الإحصائيات السريعة
              _buildQuickStats(context, stats),
              const SizedBox(height: 20),
              // نسبة الإنجاز
              _buildCompletionRate(context, stats),
              const SizedBox(height: 20),
              // توزيع الأولويات
              _buildPriorityChart(context, stats),
              const SizedBox(height: 20),
              // توزيع الفئات
              _buildCategoryStats(context, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        StatCard(
          title: 'إجمالي المهام',
          value: stats['total'].toString(),
          icon: Icons.list_alt_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        StatCard(
          title: 'مكتملة',
          value: stats['completed'].toString(),
          icon: Icons.check_circle_rounded,
          color: Colors.green,
        ),
        StatCard(
          title: 'قيد التنفيذ',
          value: stats['pending'].toString(),
          icon: Icons.pending_rounded,
          color: Colors.orange,
        ),
        StatCard(
          title: 'متأخرة',
          value: stats['overdue'].toString(),
          icon: Icons.warning_rounded,
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildCompletionRate(
      BuildContext context, Map<String, dynamic> stats) {
    final rate = (stats['completionRate'] as double) * 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معدل الإنجاز',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 0,
                          centerSpaceRadius: 40,
                          sections: [
                            PieChartSectionData(
                              color: Theme.of(context).colorScheme.primary,
                              value: rate,
                              title: '',
                              radius: 20,
                            ),
                            PieChartSectionData(
                              color: Colors.grey.shade200,
                              value: 100 - rate,
                              title: '',
                              radius: 20,
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Text(
                          '${rate.toStringAsFixed(0)}%',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLegendItem(
                        context,
                        'مكتملة',
                        stats['completed'],
                        Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      _buildLegendItem(
                        context,
                        'متبقية',
                        stats['pending'],
                        Colors.grey,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
      BuildContext context, String label, int value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        Text(
          value.toString(),
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPriorityChart(
      BuildContext context, Map<String, dynamic> stats) {
    final byPriority = stats['byPriority'] as Map<String, dynamic>;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع الأولويات',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            ...TaskPriority.values.map((priority) {
              final count = byPriority[priority.value] as int;
              final total = stats['total'] as int;
              final ratio = total == 0 ? 0.0 : count / total;
              final color = AppTheme.priorityColors[priority.value]!;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(priority.label),
                        Text(
                          '$count مهمة',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio,
                        backgroundColor: color.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryStats(BuildContext context, TaskProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المهام حسب الفئة',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            ...TaskCategory.values.map((category) {
              final count = provider.filteredTasks
                  .where((t) => t.category == category)
                  .length;

              if (count == 0) return const SizedBox.shrink();

              return ListTile(
                leading: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(category.label),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
