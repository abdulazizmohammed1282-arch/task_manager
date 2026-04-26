// ============================================================
// main.dart
// نقطة الدخول الرئيسية للتطبيق
// يُطبق مبدأ Dependency Injection عبر Provider
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/task_repository.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/task_provider.dart';
import 'presentation/screens/add_task_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/statistics_screen.dart';
import 'presentation/screens/task_detail_screen.dart';
import 'domain/entities/task.dart';

/// نقطة دخول التطبيق
void main() async {
  // ضمان تهيئة Flutter قبل تشغيل أي كود
  WidgetsFlutterBinding.ensureInitialized();

  // ضبط اتجاه الشاشة عمودياً فقط
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const TaskFlowApp());
}

/// الكلاس الجذر للتطبيق
class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // حقن تبعية مستودع المهام
        Provider<TaskRepository>(
          create: (_) => TaskRepository(),
        ),
        // حقن مزود إدارة المهام
        ChangeNotifierProxyProvider<TaskRepository, TaskProvider>(
          create: (ctx) => TaskProvider(
            repository: ctx.read<TaskRepository>(),
          ),
          update: (ctx, repo, prev) =>
              prev ?? TaskProvider(repository: repo),
        ),
        // حقن مزود الإعدادات
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            // دعم اللغة العربية
            locale: const Locale('ar', 'SA'),
            // الثيم المضيء والداكن
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            // نقطة البداية
            initialRoute: AppRoutes.splash,
            // مسارات التطبيق (Named Routes)
            onGenerateRoute: _generateRoute,
          );
        },
      ),
    );
  }

  /// دالة توليد المسارات - تتبع مبدأ Open/Closed
  static Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);

      case AppRoutes.home:
        return _buildRoute(const HomeScreen(), settings);

      case AppRoutes.addTask:
        // تمرير المهمة للتعديل إذا وُجدت
        final task = settings.arguments as Task?;
        return _buildRoute(AddTaskScreen(taskToEdit: task), settings);

      case AppRoutes.taskDetail:
        final task = settings.arguments as Task;
        return _buildRoute(TaskDetailScreen(task: task), settings);

      case AppRoutes.statistics:
        return _buildRoute(const StatisticsScreen(), settings);

      case AppRoutes.settings:
        return _buildRoute(const SettingsScreen(), settings);

      default:
        // شاشة 404 في حالة مسار غير معروف
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('صفحة غير موجودة: ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  /// بناء مسار مع تأثير انتقال سلس
  static PageRoute<dynamic> _buildRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
