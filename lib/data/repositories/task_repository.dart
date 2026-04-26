// ============================================================
// task_repository.dart
// طبقة الوصول إلى البيانات - Repository Pattern
// يُطبق مبدأ Single Responsibility و Dependency Inversion
// ============================================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/task.dart';
import '../../core/constants/app_constants.dart';

/// مستودع المهام - يُدير عمليات CRUD للمهام
/// يتبع Repository Pattern لفصل طبقة البيانات عن منطق الأعمال
class TaskRepository {
  TaskRepository({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  /// تهيئة التخزين المحلي
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// جلب جميع المهام
  Future<List<Task>> getAllTasks() async {
    await init();
    final jsonString = _prefs?.getString(AppConstants.tasksStorageKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // في حالة تلف البيانات، نعيد قائمة فارغة
      return [];
    }
  }

  /// حفظ مهمة جديدة
  Future<bool> addTask(Task task) async {
    final tasks = await getAllTasks();
    tasks.add(task);
    return _saveTasks(tasks);
  }

  /// تحديث مهمة موجودة
  Future<bool> updateTask(Task updatedTask) async {
    final tasks = await getAllTasks();
    final index = tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index == -1) return false;

    tasks[index] = updatedTask;
    return _saveTasks(tasks);
  }

  /// حذف مهمة
  Future<bool> deleteTask(String taskId) async {
    final tasks = await getAllTasks();
    tasks.removeWhere((t) => t.id == taskId);
    return _saveTasks(tasks);
  }

  /// تغيير حالة الإتمام
  Future<bool> toggleTaskCompletion(String taskId) async {
    final tasks = await getAllTasks();
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return false;

    final task = tasks[index];
    tasks[index] = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );
    return _saveTasks(tasks);
  }

  /// حذف جميع المهام المكتملة
  Future<bool> deleteCompletedTasks() async {
    final tasks = await getAllTasks();
    tasks.removeWhere((t) => t.isCompleted);
    return _saveTasks(tasks);
  }

  // ========== دوال خاصة مساعدة ==========

  /// حفظ قائمة المهام في التخزين المحلي
  Future<bool> _saveTasks(List<Task> tasks) async {
    await init();
    final jsonString = jsonEncode(tasks.map((t) => t.toJson()).toList());
    final result = await _prefs?.setString(AppConstants.tasksStorageKey, jsonString);
    return result ?? false;
  }
}
