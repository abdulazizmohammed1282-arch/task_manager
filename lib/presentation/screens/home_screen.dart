// ============================================================
// home_screen.dart
// الشاشة الرئيسية - تعرض قائمة المهام والإحصائيات السريعة
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/stats_summary_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/filter_chip_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildAppBar(context, innerBoxIsScrolled),
        ],
        body: Column(
          children: [
            // شريط البحث
            _buildSearchBar(context),
            // شريط الفلاتر
            const FilterChipRow(),
            // التبويبات
            _buildTabBar(context),
            // محتوى التبويبات
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTaskList(context, showAll: true),
                  _buildTaskList(context, showPending: true),
                  _buildTaskList(context, showCompleted: true),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFab(context),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  // ========== بناء مكونات الشاشة ==========

  Widget _buildAppBar(BuildContext context, bool innerBoxIsScrolled) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      elevation: innerBoxIsScrolled ? 4 : 0,
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeaderBackground(context),
      ),
      title: innerBoxIsScrolled
          ? Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            )
          : null,
      actions: [
        IconButton(
          icon: const Icon(Icons.bar_chart_rounded),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.statistics),
          tooltip: 'الإحصائيات',
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          tooltip: 'الإعدادات',
        ),
      ],
    );
  }

  Widget _buildHeaderBackground(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        final stats = provider.statistics;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatsSummaryCard(
                      label: 'الكل',
                      value: stats['total'].toString(),
                      icon: Icons.list_alt_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatsSummaryCard(
                      label: 'اليوم',
                      value: stats['today'].toString(),
                      icon: Icons.today_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatsSummaryCard(
                      label: 'مكتملة',
                      value: stats['completed'].toString(),
                      icon: Icons.check_circle_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatsSummaryCard(
                      label: 'متأخرة',
                      value: stats['overdue'].toString(),
                      icon: Icons.warning_rounded,
                      isWarning: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'ابحث في المهام...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<TaskProvider>().setSearchQuery('');
                  },
                )
              : null,
        ),
        onChanged: (value) {
          context.read<TaskProvider>().setSearchQuery(value);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).textTheme.bodyMedium?.color,
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: [
            Tab(text: 'الكل (${provider.filteredTasks.length})'),
            Tab(text: 'قيد التنفيذ (${provider.pendingTasks.length})'),
            Tab(text: 'مكتملة (${provider.completedTasks.length})'),
          ],
        );
      },
    );
  }

  Widget _buildTaskList(
    BuildContext context, {
    bool showAll = false,
    bool showPending = false,
    bool showCompleted = false,
  }) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        List<Task> tasks;
        if (showPending) {
          tasks = provider.filteredTasks.where((t) => !t.isCompleted).toList();
        } else if (showCompleted) {
          tasks = provider.filteredTasks.where((t) => t.isCompleted).toList();
        } else {
          tasks = provider.filteredTasks;
        }

        if (provider.loadingState == LoadingState.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tasks.isEmpty) {
          return EmptyStateWidget(
            showCompleted: showCompleted,
            onAddTask: () => Navigator.pushNamed(context, AppRoutes.addTask),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaskCard(
                task: task,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.taskDetail,
                  arguments: task,
                ),
                onToggleComplete: () =>
                    provider.toggleTaskCompletion(task.id),
                onDelete: () => _confirmDelete(context, task, provider),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.addTask),
      icon: const Icon(Icons.add_rounded),
      label: const Text('مهمة جديدة'),
      tooltip: 'إضافة مهمة جديدة',
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return NavigationBar(
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'الرئيسية',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'الإحصائيات',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_rounded),
          label: 'الإعدادات',
        ),
      ],
      selectedIndex: 0,
      onDestinationSelected: (index) {
        if (index == 1) Navigator.pushNamed(context, AppRoutes.statistics);
        if (index == 2) Navigator.pushNamed(context, AppRoutes.settings);
      },
    );
  }

  // ========== دوال مساعدة ==========

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '☀️ صباح الخير';
    if (hour < 17) return '🌤️ مساء النور';
    return '🌙 مساء الخير';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Task task,
    TaskProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: Text('هل تريد حذف "${task.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await provider.deleteTask(task.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف المهمة بنجاح')),
        );
      }
    }
  }
}
