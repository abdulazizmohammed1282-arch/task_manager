// ============================================================
// task_provider.dart
// إدارة الحالة باستخدام Provider Pattern
// يُطبق مبدأ Separation of Concerns
// ============================================================

import 'package:flutter/foundation.dart';
import '../../domain/entities/task.dart';
import '../../data/repositories/task_repository.dart';

/// حالة التحميل
enum LoadingState { idle, loading, success, error }

/// مزود حالة المهام - يُدير حالة التطبيق المركزية
class TaskProvider extends ChangeNotifier {
  TaskProvider({required TaskRepository repository})
      : _repository = repository;

  final TaskRepository _repository;

  // ========== الحالة الداخلية ==========
  List<Task> _tasks = [];
  LoadingState _loadingState = LoadingState.idle;
  String _errorMessage = '';
  String _searchQuery = '';
  TaskPriority? _filterPriority;
  TaskCategory? _filterCategory;
  bool _showCompletedOnly = false;
  String _sortBy = 'dueDate'; // dueDate | priority | createdAt | title

  // ========== Getters ==========
  LoadingState get loadingState => _loadingState;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  TaskPriority? get filterPriority => _filterPriority;
  TaskCategory? get filterCategory => _filterCategory;
  bool get showCompletedOnly => _showCompletedOnly;
  String get sortBy => _sortBy;

  /// المهام المفلترة والمرتبة
  List<Task> get filteredTasks {
    var result = List<Task>.from(_tasks);

    // فلترة بالبحث
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.description.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // فلترة بالأولوية
    if (_filterPriority != null) {
      result = result.where((t) => t.priority == _filterPriority).toList();
    }

    // فلترة بالفئة
    if (_filterCategory != null) {
      result = result.where((t) => t.category == _filterCategory).toList();
    }

    // فلترة بالحالة
    if (_showCompletedOnly) {
      result = result.where((t) => t.isCompleted).toList();
    }

    // الترتيب
    result.sort((a, b) => _compareTask(a, b));

    return result;
  }

  /// المهام غير المكتملة
  List<Task> get pendingTasks => _tasks.where((t) => !t.isCompleted).toList();

  /// المهام المكتملة
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  /// المهام المتأخرة
  List<Task> get overdueTasks => _tasks
      .where((t) => !t.isCompleted && t.dueDate.isBefore(DateTime.now()))
      .toList();

  /// المهام المستحقة اليوم
  List<Task> get todayTasks {
    final today = DateTime.now();
    return _tasks
        .where((t) =>
            !t.isCompleted &&
            t.dueDate.year == today.year &&
            t.dueDate.month == today.month &&
            t.dueDate.day == today.day)
        .toList();
  }

  /// إحصائيات عامة
  Map<String, dynamic> get statistics {
    return {
      'total': _tasks.length,
      'completed': completedTasks.length,
      'pending': pendingTasks.length,
      'overdue': overdueTasks.length,
      'today': todayTasks.length,
      'completionRate': _tasks.isEmpty
          ? 0.0
          : completedTasks.length / _tasks.length,
      'byPriority': {
        'high': _tasks.where((t) => t.priority == TaskPriority.high).length,
        'medium': _tasks.where((t) => t.priority == TaskPriority.medium).length,
        'low': _tasks.where((t) => t.priority == TaskPriority.low).length,
      },
      'byCategory': {
        for (final cat in TaskCategory.values)
          cat.value: _tasks.where((t) => t.category == cat).length,
      },
    };
  }

  // ========== العمليات ==========

  /// تحميل جميع المهام
  Future<void> loadTasks() async {
    _setLoadingState(LoadingState.loading);
    try {
      _tasks = await _repository.getAllTasks();
      _setLoadingState(LoadingState.success);
    } catch (e) {
      _errorMessage = 'حدث خطأ في تحميل المهام';
      _setLoadingState(LoadingState.error);
    }
  }

  /// إضافة مهمة جديدة
  Future<bool> addTask(Task task) async {
    try {
      final success = await _repository.addTask(task);
      if (success) {
        _tasks.add(task);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = 'حدث خطأ في إضافة المهمة';
      return false;
    }
  }

  /// تحديث مهمة
  Future<bool> updateTask(Task updatedTask) async {
    try {
      final success = await _repository.updateTask(updatedTask);
      if (success) {
        final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
        if (index != -1) {
          _tasks[index] = updatedTask;
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _errorMessage = 'حدث خطأ في تحديث المهمة';
      return false;
    }
  }

  /// حذف مهمة
  Future<bool> deleteTask(String taskId) async {
    try {
      final success = await _repository.deleteTask(taskId);
      if (success) {
        _tasks.removeWhere((t) => t.id == taskId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = 'حدث خطأ في حذف المهمة';
      return false;
    }
  }

  /// تبديل حالة الإتمام
  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    _tasks[index] = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );
    notifyListeners();

    // حفظ في الخلفية
    await _repository.updateTask(_tasks[index]);
  }

  /// حذف جميع المهام المكتملة
  Future<void> deleteAllCompleted() async {
    await _repository.deleteCompletedTasks();
    _tasks.removeWhere((t) => t.isCompleted);
    notifyListeners();
  }

  // ========== الفلترة والبحث ==========

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterPriority(TaskPriority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  void setFilterCategory(TaskCategory? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void toggleShowCompleted() {
    _showCompletedOnly = !_showCompletedOnly;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterPriority = null;
    _filterCategory = null;
    _showCompletedOnly = false;
    notifyListeners();
  }

  // ========== دوال مساعدة خاصة ==========

  void _setLoadingState(LoadingState state) {
    _loadingState = state;
    notifyListeners();
  }

  int _compareTask(Task a, Task b) {
    switch (_sortBy) {
      case 'priority':
        return b.priority.index.compareTo(a.priority.index);
      case 'createdAt':
        return b.createdAt.compareTo(a.createdAt);
      case 'title':
        return a.title.compareTo(b.title);
      case 'dueDate':
      default:
        return a.dueDate.compareTo(b.dueDate);
    }
  }
}
