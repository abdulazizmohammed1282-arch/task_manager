// ============================================================
// date_utils.dart
// أدوات مساعدة للتاريخ والوقت
// ============================================================

import 'package:intl/intl.dart';

/// مساعدات التاريخ - دوال مساعدة خالصة (Pure Functions)
class DateHelper {
  DateHelper._();

  /// تحويل DateTime إلى نص بصيغة عربية
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'ar').format(date);
  }

  /// تحويل DateTime إلى نص مختصر
  static String formatDateShort(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = target.difference(today).inDays;

    if (difference == 0) return 'اليوم';
    if (difference == 1) return 'غداً';
    if (difference == -1) return 'أمس';
    if (difference < 0) return 'منذ ${difference.abs()} أيام';
    if (difference <= 7) return 'خلال $difference أيام';

    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// التحقق من أن المهمة متأخرة
  static bool isOverdue(DateTime dueDate) {
    return dueDate.isBefore(DateTime.now());
  }

  /// التحقق من أن المهمة تستحق تذكيراً (خلال 24 ساعة)
  static bool isDueSoon(DateTime dueDate) {
    final diff = dueDate.difference(DateTime.now());
    return diff.inHours <= 24 && diff.inHours >= 0;
  }

  /// نسبة الوقت المنقضي من إجمالي الوقت
  static double getTimeProgress(DateTime createdAt, DateTime dueDate) {
    final total = dueDate.difference(createdAt).inMinutes;
    final elapsed = DateTime.now().difference(createdAt).inMinutes;
    if (total <= 0) return 1.0;
    return (elapsed / total).clamp(0.0, 1.0);
  }
}
