import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowRight01, // سهم لليمين للرجوع في اتجاه RTL العربي
            color: AppTheme.primaryColor,
            size: 24.0,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            elevation: 2,
            shadowColor: Colors.black.withAlpha(20),
          ),
        ),
        title: Text(
          'حول التطبيق',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. البطاقة التعريفية الرئيسية للرؤية والشعار
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/masaratechLogo.png',
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'مساراتك — السجل الموحد',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'المنصة الوطنية الموحدة لحجز وتتبع النقل البري في الجزائر',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondaryColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppTheme.backgroundColor),
                    const SizedBox(height: 16),
                    Text(
                      'ليست المنصة مجرد تطبيق لحجز تذاكر الحافلات، بل هي منظومة رقمية تربط وزارة النقل، مديريات النقل الولائية، شركات النقل، السائقين، والمسافرين في منصة واحدة موثوقة وقابلة للتتبع.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimaryColor,
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // 2. عنوان قسم الميزات الأساسية
            Text(
              'أبرز ميزات المنصة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            // 3. قائمة الميزات ببطاقات منفصلة وتصميم ناعم
            _buildFeatureItem(
              context,
              icon: HugeIcons.strokeRoundedQrCode,
              iconColor: AppTheme.oceanMist,
              title: 'تذكرة QR ذكية ومقاومة للتزوير',
              description: 'تُصدر التذاكر مشفرة وتعمل بدون إنترنت عند الفحص على جهاز السائق، وتتحول تلقائياً إلى مستخدمة لمنع التكرار.',
            ),
            _buildFeatureItem(
              context,
              icon: HugeIcons.strokeRoundedNavigation01,
              iconColor: AppTheme.balticBlue,
              title: 'تتبع مباشر ولحظي للرحلات',
              description: 'موقع الحافلة لحظياً على الخريطة مع وقت وصول متوقع (ETA) يُعاد حسابه تلقائياً بناءً على حركة المرور وظروف الطريق.',
            ),
            _buildFeatureItem(
              context,
              icon: HugeIcons.strokeRoundedAiMagic,
              iconColor: AppTheme.darkCyan,
              title: 'مساعد ذكي بالذكاء الاصطناعي',
              description: 'يجيب على الاستفسارات بلغة طبيعية، يقترح أفضل الرحلات، ويتوقع احتمالية التأخير بناءً على البيانات التاريخية.',
            ),
            _buildFeatureItem(
              context,
              icon: HugeIcons.strokeRoundedCoinsDollar,
              iconColor: AppTheme.primaryColor,
              title: 'تسعير ديناميكي وتلقائي',
              description: 'تعديل آلي لأسعار المقاعد المتبقية قبل موعد انطلاق الحافلة لملء المقاعد الشاغرة بأسعار وعروض منافسة.',
            ),
            
            const SizedBox(height: 24),
            
            // 4. تذييل الصفحة (Footer)
            const Text(
              'وزارة النقل والاتصالات — الجمهورية الجزائرية الديمقراطية الشعبية\nإصدار التطبيق 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required List<List<dynamic>> icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // أيقونة الميزة الدائرية المرتفعة
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: iconColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: icon,
                color: iconColor,
                size: 24.0,
              ),
            ),
            const SizedBox(width: 16),
            // نصوص الميزة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
