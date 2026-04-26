// ============================================================
// app_theme.dart
// نظام الألوان والتصميم المركزي للتطبيق
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// نظام تصميم التطبيق المركزي
/// يتبع مبدأ Single Responsibility - مسؤولية واحدة فقط
class AppTheme {
  AppTheme._();

  // ========================================
  // ألوان الوضع الفاتح (Light Mode)
  // ========================================
  static const Color _primaryColor = Color(0xFF6C63FF);
  static const Color _primaryLight = Color(0xFF9C94FF);
  static const Color _primaryDark = Color(0xFF3D35CC);
  static const Color _accentColor = Color(0xFFFF6584);
  static const Color _successColor = Color(0xFF4CAF50);
  static const Color _warningColor = Color(0xFFFFC107);
  static const Color _errorColor = Color(0xFFFF5252);
  static const Color _backgroundColor = Color(0xFFF8F9FE);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _textPrimary = Color(0xFF2D3748);
  static const Color _textSecondary = Color(0xFF718096);

  // ========================================
  // ألوان الوضع الداكن (Dark Mode)
  // ========================================
  static const Color _darkBackground = Color(0xFF1A1A2E);
  static const Color _darkSurface = Color(0xFF16213E);
  static const Color _darkCard = Color(0xFF0F3460);
  static const Color _darkTextPrimary = Color(0xFFE2E8F0);
  static const Color _darkTextSecondary = Color(0xFFA0AEC0);

  /// ألوان أولوية المهام
  static const Map<String, Color> priorityColors = {
    'low': Color(0xFF4CAF50),
    'medium': Color(0xFFFFC107),
    'high': Color(0xFFFF5252),
  };

  /// ألوان فئات المهام
  static const List<Color> categoryColors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6584),
    Color(0xFF4CAF50),
    Color(0xFFFFC107),
    Color(0xFF00BCD4),
    Color(0xFFFF9800),
  ];

  /// بناء الثيم الفاتح
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _primaryColor,
        secondary: _accentColor,
        surface: _surfaceColor,
        error: _errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _textPrimary,
      ),
      scaffoldBackgroundColor: _backgroundColor,
      textTheme: _buildTextTheme(isDark: false),
      appBarTheme: _buildAppBarTheme(isDark: false),
      cardTheme: _buildCardTheme(),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      floatingActionButtonTheme: _buildFabTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(isDark: false),
      navigationBarTheme: _buildNavigationBarTheme(isDark: false),
      extensions: const [
        CustomColors(
          success: _successColor,
          warning: _warningColor,
          primaryLight: _primaryLight,
          primaryDark: _primaryDark,
          textSecondary: _textSecondary,
          darkCard: _darkCard,
        ),
      ],
    );
  }

  /// بناء الثيم الداكن
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: _primaryLight,
        secondary: _accentColor,
        surface: _darkSurface,
        error: _errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _darkTextPrimary,
      ),
      scaffoldBackgroundColor: _darkBackground,
      textTheme: _buildTextTheme(isDark: true),
      appBarTheme: _buildAppBarTheme(isDark: true),
      cardTheme: _buildCardTheme(isDark: true),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      floatingActionButtonTheme: _buildFabTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(isDark: true),
      navigationBarTheme: _buildNavigationBarTheme(isDark: true),
      extensions: const [
        CustomColors(
          success: _successColor,
          warning: _warningColor,
          primaryLight: _primaryLight,
          primaryDark: _primaryDark,
          textSecondary: _darkTextSecondary,
          darkCard: _darkCard,
        ),
      ],
    );
  }

  // ========== بناء عناصر الثيم الفرعية ==========

  static TextTheme _buildTextTheme({required bool isDark}) {
    final color = isDark ? _darkTextPrimary : _textPrimary;
    return GoogleFonts.cairoTextTheme(
      TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: color,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: color),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: isDark ? _darkTextSecondary : _textSecondary,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  static AppBarTheme _buildAppBarTheme({required bool isDark}) {
    return AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: isDark ? _darkSurface : _surfaceColor,
      foregroundColor: isDark ? _darkTextPrimary : _textPrimary,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isDark ? _darkTextPrimary : _textPrimary,
      ),
    );
  }

  static CardThemeData _buildCardTheme({bool isDark = false}) {
    return CardThemeData(
      elevation: isDark ? 0 : 4,
      shadowColor: _primaryColor.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? _darkCard : _surfaceColor,
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  static FloatingActionButtonThemeData _buildFabTheme() {
    return const FloatingActionButtonThemeData(
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
      elevation: 8,
      shape: CircleBorder(),
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme({
    required bool isDark,
  }) {
    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? _darkCard : Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? _darkTextSecondary.withValues(alpha: 0.2) : Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor),
      ),
      labelStyle: TextStyle(
        color: isDark ? _darkTextSecondary : _textSecondary,
      ),
      hintStyle: TextStyle(
        color: isDark ? _darkTextSecondary : _textSecondary,
      ),
    );
  }

  static NavigationBarThemeData _buildNavigationBarTheme({
    required bool isDark,
  }) {
    return NavigationBarThemeData(
      backgroundColor: isDark ? _darkSurface : _surfaceColor,
      indicatorColor: _primaryColor.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.all(
        GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// ألوان مخصصة إضافية كـ Extension على ThemeData
@immutable
class CustomColors extends ThemeExtension<CustomColors> {
  const CustomColors({
    required this.success,
    required this.warning,
    required this.primaryLight,
    required this.primaryDark,
    required this.textSecondary,
    required this.darkCard,
  });

  final Color success;
  final Color warning;
  final Color primaryLight;
  final Color primaryDark;
  final Color textSecondary;
  final Color darkCard;

  @override
  CustomColors copyWith({
    Color? success,
    Color? warning,
    Color? primaryLight,
    Color? primaryDark,
    Color? textSecondary,
    Color? darkCard,
  }) {
    return CustomColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      textSecondary: textSecondary ?? this.textSecondary,
      darkCard: darkCard ?? this.darkCard,
    );
  }

  @override
  CustomColors lerp(CustomColors? other, double t) {
    if (other is! CustomColors) return this;
    return CustomColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      darkCard: Color.lerp(darkCard, other.darkCard, t)!,
    );
  }
}
