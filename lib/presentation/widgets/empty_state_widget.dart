// empty_state_widget.dart
import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    this.showCompleted = false,
    required this.onAddTask,
  });

  final bool showCompleted;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showCompleted
                  ? Icons.task_alt_rounded
                  : Icons.inbox_rounded,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              showCompleted ? 'لا توجد مهام مكتملة' : 'لا توجد مهام',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              showCompleted
                  ? 'أكمل بعض المهام لتظهر هنا'
                  : 'ابدأ بإضافة مهمتك الأولى!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (!showCompleted) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAddTask,
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة مهمة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
