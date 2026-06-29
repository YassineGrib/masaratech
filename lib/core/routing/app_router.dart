import 'package:flutter/material.dart';
import '../../features/search_map/presentation/screens/main_shell_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/about_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';

class AppRouter {
  AppRouter._();

  // أسماء المسارات (Route Names)
  static const String initialRoute = '/';
  static const String auth = '/auth'; // شاشة تسجيل الدخول
  static const String signup = '/signup'; // شاشة إنشاء حساب جديد
  static const String searchMap = '/search-map';
  static const String ticket = '/ticket';
  static const String tracking = '/tracking';
  static const String fleet = '/fleet';
  static const String about = '/about';

  // معالج التوجيه (Route Generator)
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case initialRoute:
        return MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
        );
      case auth:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );
      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
        );
      case searchMap:
        return MaterialPageRoute(
          builder: (_) => const MainShellScreen(),
        );
      case about:
        return MaterialPageRoute(
          builder: (_) => const AboutScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('لا يوجد مسار معرّف لـ: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
