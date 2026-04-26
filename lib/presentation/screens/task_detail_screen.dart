// ============================================================
// task_detail_screen.dart
// شاشة تفاصيل المهمة
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../../core/constants/app_constants.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.task});
  final Task task;

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.priorityColors[task.priority.value]!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // رأس الشاشة
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      priorityColor,
                      priorityColor.withOpacity(0.7),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // فئة المهمة
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${task.category.emoji} ${task.category.label}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // عنوان المهمة
                        Text(
                          task.title,
                          style:
                              Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.addTask,
                  arguments: task,
                ),
              ),
            ],
          ),
          // محتوى التفاصيل
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // حالة الإتمام
                  _buildCompletionStatus(context),
                  const SizedBox(height: 16),
                  // معلومات المهمة
                  _buildInfoCard(context, priorityColor),
                  const SizedBox(height: 16),
                  // الوصف
                  if (task.description.isNotEmpty) ...[
                    _buildDescriptionCard(context),
                    const SizedBox(height: 16),
                  ],
                  // الوسوم
                  if (task.tags.isNotEmpty) ...[
                    _buildTagsCard(context),
                    const SizedBox(height: 16),
                  ],
                  // أزرار الإجراءات
                  _buildActionButtons(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionStatus(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        // نجلب المهمة المحدثة من المزود
        final currentTask = provider.filteredTasks.firstWhere(
          (t) => t.id == task.id,
          orElse: () => task,
        );

        return Card(
          child: ListTile(
            leading: Icon(
              currentTask.isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: currentTask.isCompleted ? Colors.green : Colors.grey,
              size: 32,
            ),
            title: Text(
              currentTask.isCompleted ? 'مكتملة ✅' : 'قيد التنفيذ 🔄',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 18,
                    color: currentTask.isCompleted ? Colors.green : null,
                  ),
            ),
            subtitle: currentTask.completedAt != null
                ? Text(
                    'اكتملت في: ${currentTask.completedAt!.day}/${currentTask.completedAt!.month}/${currentTask.completedAt!.year}',
                  )
                : null,
            trailing: Switch(
              value: currentTask.isCompleted,
              onChanged: (_) => provider.toggleTaskCompletion(task.id),
              activeColor: Colors.green,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(BuildContext context, Color priorityColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow(
              context,
              icon: Icons.flag_rounded,
              color: priorityColor,
              label: 'الأولوية',
              value: task.priority.label,
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.calendar_today_rounded,
              color: Theme.of(context).colorScheme.primary,
              label: 'تاريخ الاستحقاق',
              value: DateHelper.formatDateShort(task.dueDate),
            ),
            const Divider(),
            _buildInfoRow(
              context,
              icon: Icons.access_time_rounded,
              color: Colors.grey,
              label: 'تاريخ الإنشاء',
              value: DateHelper.formatDate(task.createdAt),
            ),
            if (DateHelper.isOverdue(task.dueDate) && !task.isCompleted) ...[
              const Divider(),
              _buildInfoRow(
                context,
                icon: Icons.warning_rounded,
                color: Colors.red,
                label: 'التنبيه',
                value: 'هذه المهمة متأخرة!',
                valueColor: Colors.red,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الوصف',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 16,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الوسوم',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 16,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: task.tags
                  .map(
                    (tag) => Chip(
                      label: Text('#$tag'),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.addTask,
              arguments: task,
            ),
            icon: const Icon(Icons.edit_rounded),
            label: const Text('تعديل'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _deleteTask(context),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('حذف'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _deleteTask(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: Text('هل أنت متأكد من حذف "${task.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<TaskProvider>().deleteTask(task.id);
      if (context.mounted) Navigator.pop(context);
    }
  }
}
