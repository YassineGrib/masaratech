import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/localization/app_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MasaratechApp());
}

class MasaratechApp extends StatelessWidget {
  const MasaratechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      
      // إعداد اللغات المدعومة واللغة العربية كلغة افتراضية
      locale: const Locale(AppConstants.localeArabic), 
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,

      // إدارة التنقل والمسارات
      initialRoute: AppRouter.initialRoute,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
