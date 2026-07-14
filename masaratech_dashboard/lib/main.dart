import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/dashboard_theme.dart';
import 'features/dashboard/admin_dashboard_shell.dart';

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
    return MaterialApp(
      title: 'لوحة تحكم مساراتك',
      debugShowCheckedModeBanner: false,
      theme: DashboardTheme.lightTheme,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AdminDashboardShell(),
      ),
    );
  }
}
