import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DashboardTheme {
  // الألوان المعتمدة للهوية البصرية لمشروع مساراتك
  static const Color yaleBlue = Color(0xFF144066);       // اللون الأساسي
  static const Color balticBlue = Color(0xFF18639C);     // اللون الثانوي
  static const Color darkCyan = Color(0xFF168795);       // أزرار ومؤشرات
  static const Color oceanMist = Color(0xFF27B0A0);      // الألوان التفاعلية والتميز
  static const Color alabasterGrey = Color(0xFFEAEAEA);  // الخلفية الأساسية
  static const Color textPrimaryColor = Color(0xFF2B2B2B);
  static const Color textSecondaryColor = Color(0xFF757575);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: yaleBlue,
      scaffoldBackgroundColor: alabasterGrey,
      colorScheme: const ColorScheme.light(
        primary: yaleBlue,
        secondary: balticBlue,
        tertiary: darkCyan,
        surface: Colors.white,
      ),
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(
        const TextTheme(
          titleLarge: TextStyle(color: yaleBlue, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(color: textPrimaryColor, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: textPrimaryColor),
          bodyMedium: TextStyle(color: textSecondaryColor),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: yaleBlue,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
