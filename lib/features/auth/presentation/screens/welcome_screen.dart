import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // نصوص الشاشة باللغة العربية
    const welcomeTitle = 'مساراتك';
    const welcomeSubtitle = 'منصتك الوطنية الموحدة لحجز وتتبع النقل البري في الجزائر';
    const startButtonText = 'انطلق الآن';

    return Scaffold(
      body: Stack(
        children: [
          // 1. صورة الخلفية المغطية للشاشة بالكامل مع طبقة تظليل داكنة لتحسين وضوح النصوص
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome_screen_pg.png',
              fit: BoxFit.cover,
            ),
          ),
          
          // طبقة تدرج داكن (Dark Gradient Overlay) لحماية النصوص وضمان التباين العالي
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withAlpha(120), // تظليل خفيف في الأعلى للأيقونة
                    Colors.black.withAlpha(40),  // منطقة الوسط شفافة نسبياً لرؤية الخلفية
                    Colors.black.withAlpha(200), // تظليل داكن في الأسفل لتوضيح الأزرار والنصوص
                  ],
                ),
              ),
            ),
          ),

          // 2. المحتوى الرئيسي للشاشة
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // شريط الرأس العلوي: زر معلومات حول التطبيق (About) في اليمين (البداية في RTL) بدون ديكورايشن ولون Ocean Mist
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(context, AppRouter.about);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(
                          Icons.info,
                          color: AppTheme.oceanMist.withAlpha(180), // شفافة قليلاً (opacity ~70%)
                          size: 32.0, // جعلها بحجم مناسب وواضح كالصورة
                        ),
                        tooltip: 'حول التطبيق',
                      ),
                    ],
                  ),
                  
                  // Spacer واحد يدفع كل المحتوى التالي ليكون في الأسفل
                  const Spacer(),

                  // الشعار (Logo) بـ 50% شفافية فوق اسم التطبيق
                  Opacity(
                    opacity: 0.8,
                    child: Image.asset(
                      'assets/images/masaratechLogo.png',
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // اسم التطبيق مع تدرج أو خط عريض (تم نقله للأسفل بالقرب من الزر)
                  Text(
                    welcomeTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                          offset: const Offset(0, 2),
                          blurRadius: 4.0,
                          color: Colors.black.withAlpha(150),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // الوصف الفرعي للتطبيق
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      welcomeSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withAlpha(220),
                        fontSize: 16,
                        height: 1.5,
                        shadows: [
                          Shadow(
                            offset: const Offset(0, 1),
                            blurRadius: 3.0,
                            color: Colors.black.withAlpha(150),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32), // مسافة تفصل النصوص عن زر الانطلاق

                  // 4. زر الانطلاق (Go Button) بتصميم Premium Soft UI متناسق مع لوحة الألوان
                  ElevatedButton(
                    onPressed: () {
                      // الانتقال إلى شاشة تسجيل الدخول
                      Navigator.pushReplacementNamed(context, AppRouter.auth);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.oceanMist, // لون مستوحى من لوحة الألوان (Ocean Mist) ليعطي طاقة وانطلاق
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18.0),
                      elevation: 4,
                      shadowColor: AppTheme.oceanMist.withAlpha(100),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24.0)),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          startButtonText,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // أيقونة سهم تشير إلى اليسار (الاتجاه الأمامي في اللغة العربية RTL)
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedArrowLeft01,
                          color: Colors.white,
                          size: 24.0,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
