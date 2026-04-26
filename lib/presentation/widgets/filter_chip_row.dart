// filter_chip_row.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';

class FilterChipRow extends StatelessWidget {
  const FilterChipRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              // زر إعادة الضبط
              if (provider.filterPriority != null ||
                  provider.filterCategory != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ActionChip(
                    label: const Text('مسح الفلاتر'),
                    avatar: const Icon(Icons.clear_rounded, size: 16),
                    onPressed: provider.clearFilters,
                    backgroundColor:
                        Theme.of(context).colorScheme.errorContainer,
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              // فلاتر الأولوية
              ...TaskPriority.values.map((priority) {
                final isSelected = provider.filterPriority == priority;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: Text(priority.label),
                    selected: isSelected,
                    onSelected: (_) => provider.setFilterPriority(
                      isSelected ? null : priority,
                    ),
                    selectedColor: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.2),
                  ),
                );
              }),
              // ترتيب
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: PopupMenuButton<String>(
                  child: Chip(
                    label: const Text('ترتيب'),
                    avatar: const Icon(Icons.sort_rounded, size: 16),
                  ),
                  onSelected: provider.setSortBy,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: 'dueDate', child: Text('تاريخ الاستحقاق')),
                    PopupMenuItem(value: 'priority', child: Text('الأولوية')),
                    PopupMenuItem(value: 'createdAt', child: Text('تاريخ الإنشاء')),
                    PopupMenuItem(value: 'title', child: Text('الاسم أبجدياً')),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
