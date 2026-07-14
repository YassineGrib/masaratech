import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/dashboard_theme.dart';
import 'features/dashboard/admin_dashboard_shell.dart';
import 'features/landing/landing_page.dart';
import 'features/auth/admin_login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MasaratechDashboardApp());
}

class MasaratechDashboardApp extends StatelessWidget {
  const MasaratechDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    // تحديد المسار البدئي بناءً على رابط الموقع المستدعى (Multisite Hosting)
    String initialRoute = '/';
    final host = Uri.base.host.toLowerCase();
    if (host.contains('admin') || host.contains('dashboard') || host.contains('localhost')) {
      initialRoute = '/login';
    }

    return MaterialApp(
      title: 'مساراتك - منصة حجز وتتبع الحافلات',
      debugShowCheckedModeBanner: false,
      theme: DashboardTheme.lightTheme,
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        Widget builder;
        switch (settings.name) {
          case '/':
            builder = const LandingPage();
            break;
          case '/login':
            builder = const AdminLoginPage();
            break;
          case '/dashboard':
            // حماية المسار: التحقق من تسجيل دخول المدير
            if (AuthState.isAuthenticated) {
              builder = const AdminDashboardShell();
            } else {
              builder = const AdminLoginPage();
            }
            break;
          default:
            builder = const LandingPage();
        }
        return MaterialPageRoute(
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: builder,
          ),
          settings: settings,
        );
      },
    );
  }
}
