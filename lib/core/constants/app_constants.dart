// ============================================================
// app_constants.dart
// ثوابت التطبيق - تُجمع في مكان واحد وفق مبدأ DRY
// ============================================================

/// ثوابت التطبيق العامة
class AppConstants {
  AppConstants._(); // منع إنشاء كائن من هذه الكلاس (Utility Class)

  /// اسم التطبيق
  static const String appName = 'TaskFlow';

  /// مفتاح التخزين المحلي للمهام
  static const String tasksStorageKey = 'tasks_data';

  /// مفتاح التخزين المحلي للإعدادات
  static const String settingsStorageKey = 'app_settings';

  /// الحد الأقصى لطول عنوان المهمة
  static const int maxTitleLength = 100;

  /// الحد الأقصى لطول وصف المهمة
  static const int maxDescriptionLength = 500;
}

/// فئات الأولوية
class PriorityConstants {
  PriorityConstants._();

  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
}

/// مسارات الشاشات
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String addTask = '/add-task';
  static const String taskDetail = '/task-detail';
  static const String statistics = '/statistics';
  static const String settings = '/settings';
  static const String splash = '/splash';
}
