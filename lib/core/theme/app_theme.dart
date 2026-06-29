import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // لوحة ألوان التطبيق الرسمية (Official Color Palette)
  static const Color yaleBlue = Color(0xFF144066);
  static const Color balticBlue = Color(0xFF18639C);
  static const Color darkCyan = Color(0xFF168795);
  static const Color oceanMist = Color(0xFF27B0A0);
  static const Color alabasterGrey = Color(0xFFEAEAEA);

  // تعيين الألوان للسمات الأساسية
  static const Color primaryColor = yaleBlue;
  static const Color secondaryColor = balticBlue;
  static const Color backgroundColor = alabasterGrey;
  static const Color cardColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF0B1E2D); // رمادي كحلي داكن جداً وممتاز للنصوص
  static const Color textSecondaryColor = Color(0xFF4A5D6E); // رمادي كحلي متوسط للمعلومات الثانوية


  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: cardColor,
      
      // تعيين الخط العربي الافتراضي للتطبيق (IBM Plex Sans Arabic)
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(
        ThemeData.light().textTheme.copyWith(
          displayLarge: const TextStyle(color: textPrimaryColor, fontWeight: FontWeight.bold),
          titleLarge: const TextStyle(color: textPrimaryColor, fontWeight: FontWeight.w600),
          bodyLarge: const TextStyle(color: textPrimaryColor, fontWeight: FontWeight.normal),
          bodyMedium: const TextStyle(color: textSecondaryColor, fontWeight: FontWeight.normal),
        ),
      ),

      // ستايل البطاقات مع زوايا دائرية كبيرة وظلال ناعمة (Soft UI / Neumorphic-lite)
      cardTheme: const CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.all(8.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24.0)),
        ),
      ),

      // ستايل الأزرار الأساسية كاملة العرض
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primaryColor.withAlpha(76),
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          textStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ستايل أزرار الأيقونات الدائرية المرتفعة للإجراءات السريعة
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: cardColor,
          foregroundColor: primaryColor,
          elevation: 4,
          shadowColor: Colors.black.withAlpha(25),
          padding: const EdgeInsets.all(12.0),
          shape: const CircleBorder(),
        ),
      ),

      // ستايل شريط المدخلات (Input Fields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF2F4F7), // لون رمادي ناعم جداً ومميز للتمييز عن خلفية الكارت البيضاء
        contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
          borderSide: BorderSide(color: Color(0xFFE2E8F0), width: 1.0), // إطار خفيف جداً لتعريف حواف المدخلات
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
          borderSide: BorderSide(color: Color(0xFFE2E8F0), width: 1.0), // إطار خفيف غير نشط
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
          borderSide: BorderSide(color: primaryColor, width: 1.5), // إطار بلون الهوية الرئيسي عند التركيز
        ),
        hintStyle: GoogleFonts.ibmPlexSansArabic(
          color: textSecondaryColor.withAlpha(153),
          fontSize: 14,
        ),
      ),
    );
  }
}
