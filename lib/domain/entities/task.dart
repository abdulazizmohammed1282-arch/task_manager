// ============================================================
// task.dart
// نموذج المهمة - الكيان الأساسي في التطبيق
// يُطبق مبادئ Immutability و Encapsulation
// ============================================================

import 'package:uuid/uuid.dart';

/// أولوية المهمة
enum TaskPriority {
  low('low', 'منخفضة'),
  medium('medium', 'متوسطة'),
  high('high', 'عالية');

  const TaskPriority(this.value, this.label);
  final String value;
  final String label;

  static TaskPriority fromString(String value) {
    return TaskPriority.values.firstWhere(
      (p) => p.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

/// فئة المهمة
enum TaskCategory {
  personal('personal', 'شخصي', '👤'),
  work('work', 'عمل', '💼'),
  study('study', 'دراسة', '📚'),
  health('health', 'صحة', '❤️'),
  shopping('shopping', 'تسوق', '🛒'),
  other('other', 'أخرى', '📌');

  const TaskCategory(this.value, this.label, this.emoji);
  final String value;
  final String label;
  final String emoji;

  static TaskCategory fromString(String value) {
    return TaskCategory.values.firstWhere(
      (c) => c.value == value,
      orElse: () => TaskCategory.other,
    );
  }
}

/// كيان المهمة - Immutable Data Class
/// يُطبق مبدأ DRY من خلال copyWith
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.dueDate,
    required this.createdAt,
    this.isCompleted = false,
    this.completedAt,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskCategory category;
  final DateTime dueDate;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;
  final List<String> tags;

  /// إنشاء مهمة جديدة بمعرف تلقائي
  factory Task.create({
    required String title,
    required String description,
    required TaskPriority priority,
    required TaskCategory category,
    required DateTime dueDate,
    List<String> tags = const [],
  }) {
    return Task(
      id: const Uuid().v4(),
      title: title,
      description: description,
      priority: priority,
      category: category,
      dueDate: dueDate,
      createdAt: DateTime.now(),
      tags: tags,
    );
  }

  /// نسخ المهمة مع تغيير بعض الخصائص (Immutable Update Pattern)
  Task copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    TaskCategory? category,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? completedAt,
    List<String>? tags,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      tags: tags ?? this.tags,
    );
  }

  /// تحويل المهمة إلى Map لحفظها في التخزين المحلي
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.value,
      'category': category.value,
      'dueDate': dueDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'tags': tags,
    };
  }

  /// إنشاء مهمة من Map (Factory Constructor)
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: TaskPriority.fromString(json['priority'] as String),
      category: TaskCategory.fromString(json['category'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  /// التحقق من تساوي الكائنات
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Task(id: $id, title: $title, isCompleted: $isCompleted)';
}
