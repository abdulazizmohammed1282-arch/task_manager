// ============================================================
// settings_screen.dart
// شاشة الإعدادات
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // قسم المظهر
              _buildSectionHeader(context, 'المظهر والعرض'),
              _buildSettingCard(
                context,
                children: [
                  SwitchListTile(
                    value: settings.isDarkMode,
                    onChanged: (_) => settings.toggleDarkMode(),
                    title: const Text('الوضع الداكن'),
                    subtitle: const Text('تفعيل الثيم الداكن'),
                    secondary: Icon(
                      settings.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // قسم الإشعارات
              _buildSectionHeader(context, 'الإشعارات'),
              _buildSettingCard(
                context,
                children: [
                  SwitchListTile(
                    value: settings.notificationsEnabled,
                    onChanged: settings.setNotifications,
                    title: const Text('تفعيل الإشعارات'),
                    subtitle: const Text('تلقي تذكيرات بالمهام المستحقة'),
                    secondary: const Icon(Icons.notifications_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // قسم البيانات
              _buildSectionHeader(context, 'إدارة البيانات'),
              _buildSettingCard(
                context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.delete_sweep_rounded,
                        color: Colors.orange),
                    title: const Text('حذف المهام المكتملة'),
                    subtitle: const Text('إزالة جميع المهام المنتهية'),
                    onTap: () => _deleteCompletedTasks(context),
                  ),
                  const Divider(),
                  ListTile(
                    leading:
                        const Icon(Icons.delete_forever_rounded, color: Colors.red),
                    title: const Text('حذف جميع البيانات'),
                    subtitle: const Text('مسح جميع المهام نهائياً'),
                    onTap: () => _confirmDeleteAll(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // معلومات التطبيق
              _buildSectionHeader(context, 'عن التطبيق'),
              _buildSettingCard(
                context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: const Text('إصدار التطبيق'),
                    trailing: const Text('1.0.0'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.code_rounded),
                    title: const Text('اسم التطبيق'),
                    trailing: const Text(AppConstants.appName),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.person_rounded),
                    title: const Text('المطوّر'),
                    trailing: const Text('طالب Flutter'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildSettingCard(BuildContext context,
      {required List<Widget> children}) {
    return Card(
      child: Column(children: children),
    );
  }

  Future<void> _deleteCompletedTasks(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المكتملة'),
        content: const Text('سيتم حذف جميع المهام المكتملة. هل تريد المتابعة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<TaskProvider>().deleteAllCompleted();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف المهام المكتملة')),
        );
      }
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ تحذير'),
        content: const Text(
          'سيتم حذف جميع البيانات نهائياً ولا يمكن استردادها. هل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final provider = context.read<TaskProvider>();
      final tasks = provider.filteredTasks;
      for (final task in tasks) {
        await provider.deleteTask(task.id);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف جميع البيانات')),
        );
      }
    }
  }
}
