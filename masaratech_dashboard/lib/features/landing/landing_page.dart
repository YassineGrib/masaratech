import 'package:flutter/material.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../../core/theme/dashboard_theme.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 900;

    return Scaffold(
      backgroundColor: DashboardTheme.alabasterGrey,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. شريط التنقل العلوي (Navbar)
            _buildNavbar(context),

            // 2. الهيرو (Hero Section)
            _buildHero(context, isDesktop),

            // 3. قسم المميزات (Bento Features)
            _buildFeatures(context),

            // 4. قسم المعاينة والتحميل (Download Section)
            _buildDownloadSection(context, isDesktop),

            // 5. التذييل (Footer)
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbar(BuildContext context) {
    return Container(
      height: 80,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Row(
        children: [
          // اللوجو والعنوان
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: DashboardTheme.oceanMist.withAlpha(38),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: DashboardTheme.oceanMist,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'مساراتك',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: DashboardTheme.yaleBlue,
            ),
          ),
          const Spacer(),
          // زر الانتقال إلى لوحة التحكم
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/login');
            },
            icon: const Icon(Icons.admin_panel_settings_rounded, size: 18),
            label: const Text(
              'لوحة التحكم الإدارية',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: DashboardTheme.yaleBlue,
              side: const BorderSide(color: DashboardTheme.yaleBlue, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, bool isDesktop) {
    return Stack(
      children: [
        // الخلفية الجمالية بنمط المسارات والخطوط المتموجة كغطاء
        Positioned.fill(
          child: CustomPaint(
            painter: HeroBackgroundPainter(),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 100.0),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
          ),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: DashboardTheme.oceanMist.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '🚀 تطبيق حجز وتتبع الحافلات الأول في الجزائر',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: DashboardTheme.oceanMist,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'سافر بذكاء، احجز تذكرتك وتتبع رحلتك حياً مع مساراتك',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: DashboardTheme.yaleBlue,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تطبيق مساراتك يمنحك تجربة حجز تذاكر الحافلات الوطنية بلمسة واحدة، مع إمكانية التتبع الفوري للحافلة والسائق لضمان سلامتك وراحتك طوال الطريق.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: DashboardTheme.textSecondaryColor,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          _simulateApkDownload(context);
                        },
                        icon: const Icon(Icons.android_rounded, color: Colors.white, size: 22),
                        label: const Text(
                          'تحميل تطبيق الأندرويد (ZIP)',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DashboardTheme.oceanMist,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 22),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        icon: const Icon(Icons.login_rounded, color: DashboardTheme.yaleBlue, size: 20),
                        label: const Text(
                          'دخول المشرفين',
                          style: TextStyle(color: DashboardTheme.yaleBlue, fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: DashboardTheme.yaleBlue, width: 1.5),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 22),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatures(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 80.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              const Text(
                'لماذا تختار تطبيق مساراتك؟',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: DashboardTheme.yaleBlue,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'الميزات المتكاملة والذكية لضمان أفضل تجربة سفر وتتبع.',
                style: TextStyle(fontSize: 13, color: DashboardTheme.textSecondaryColor),
              ),
              const SizedBox(height: 40),
              
              // شبكة Bento
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 380,
                  mainAxisExtent: 220,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                children: [
                  _buildFeatureCard(
                    title: 'حجز التذاكر فوري وآمن',
                    desc: 'احجز مكانك في ثوانٍ وادفع إلكترونياً عبر البطاقة الذهبية أو البنكية بثقة مطلقة.',
                    icon: Icons.confirmation_num_rounded,
                    color: DashboardTheme.yaleBlue,
                  ),
                  _buildFeatureCard(
                    title: 'تتبع الحافلة حياً (Live GPS)',
                    desc: 'شاهد مكان الحافلة الفعلي وحركتها على الخريطة لتصل إلى المحطة في الوقت المناسب.',
                    icon: Icons.map_rounded,
                    color: DashboardTheme.oceanMist,
                  ),
                  _buildFeatureCard(
                    title: 'تأكيد الحجز بـ QR Code',
                    desc: 'احصل على تذكرتك الرقمية مع كود استجابة سريعة QR للمسح السهل والصعود السريع.',
                    icon: Icons.qr_code_2_rounded,
                    color: DashboardTheme.balticBlue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: DashboardTheme.yaleBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              style: const TextStyle(fontSize: 12, color: DashboardTheme.textSecondaryColor, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadSection(BuildContext context, bool isDesktop) {
    return Container(
      color: DashboardTheme.yaleBlue,
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 80.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'جاهز للانطلاق؟ حمل تطبيق مساراتك الآن!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'استمتع بتجربة سفر فريدة ومريحة. تطبيق الأندرويد متوفر حالياً بصيغة ZIP مضغوطة تشمل ملف الـ APK للتثبيت المباشر.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        _simulateApkDownload(context);
                      },
                      icon: const Icon(Icons.download_rounded, color: DashboardTheme.yaleBlue, size: 20),
                      label: const Text(
                        'تحميل الملف المضغوط (ZIP)',
                        style: TextStyle(
                          color: DashboardTheme.yaleBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DashboardTheme.oceanMist,
                        foregroundColor: DashboardTheme.yaleBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop) ...[
                const SizedBox(width: 40),
                const Expanded(
                  flex: 3,
                  child: Center(
                    child: Icon(
                      Icons.cloud_download_rounded,
                      size: 140,
                      color: DashboardTheme.oceanMist,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 40.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '© 2026 مساراتك (masaratech). جميع الحقوق محفوظة.',
                style: TextStyle(fontSize: 11, color: DashboardTheme.textSecondaryColor),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text(
                  'دخول المشرفين لوحة الإدارة',
                  style: TextStyle(fontSize: 11, color: DashboardTheme.oceanMist, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _simulateApkDownload(BuildContext context) {
    // إشعار بالتحميل
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جاري بدء تحميل ملف masaratech.zip...'),
        backgroundColor: DashboardTheme.oceanMist,
        duration: Duration(seconds: 3),
      ),
    );
    // تفعيل التحميل الحقيقي في المتصفح
    html.AnchorElement(href: '/masaratech.zip')
      ..setAttribute('download', 'masaratech.zip')
      ..click();
  }
}

class HeroBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // رسم تدرج لوني للخلفية كغطاء ناعم
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white,
          const Color(0xFFEAEAEA).withAlpha(127),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final paint1 = Paint()
      ..color = const Color(0xFF144066).withAlpha(12) // Yale Blue very soft
      ..style = PaintingStyle.fill;

    // Draw flowing wave 1
    final path1 = Path();
    path1.moveTo(0, size.height * 0.85);
    path1.quadraticBezierTo(
      size.width * 0.25, size.height * 0.70,
      size.width * 0.50, size.height * 0.85,
    );
    path1.quadraticBezierTo(
      size.width * 0.75, size.height * 0.98,
      size.width, size.height * 0.80,
    );
    path1.lineTo(size.width, size.height);
    path1.lineTo(0, size.height);
    path1.close();
    canvas.drawPath(path1, paint1);

    // Draw flowing wave 2
    final paint2 = Paint()
      ..color = const Color(0xFF27B0A0).withAlpha(10) // Ocean Mist very soft
      ..style = PaintingStyle.fill;
    final path2 = Path();
    path2.moveTo(0, size.height * 0.90);
    path2.quadraticBezierTo(
      size.width * 0.30, size.height * 0.98,
      size.width * 0.60, size.height * 0.80,
    );
    path2.quadraticBezierTo(
      size.width * 0.85, size.height * 0.70,
      size.width, size.height * 0.85,
    );
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();
    canvas.drawPath(path2, paint2);

    // Draw network connection dots/paths (representing travel routes)
    final dotPaint = Paint()
      ..color = const Color(0xFF18639C).withAlpha(15) // Baltic Blue
      ..style = PaintingStyle.fill;
    
    final linePaint = Paint()
      ..color = const Color(0xFF168795).withAlpha(10)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final points = [
      Offset(size.width * 0.08, size.height * 0.25),
      Offset(size.width * 0.18, size.height * 0.50),
      Offset(size.width * 0.12, size.height * 0.80),
      Offset(size.width * 0.92, size.height * 0.20),
      Offset(size.width * 0.88, size.height * 0.55),
      Offset(size.width * 0.82, size.height * 0.82),
    ];

    // Connect dots
    canvas.drawLine(points[0], points[1], linePaint);
    canvas.drawLine(points[1], points[2], linePaint);
    canvas.drawLine(points[3], points[4], linePaint);
    canvas.drawLine(points[4], points[5], linePaint);
    canvas.drawLine(points[1], points[4], linePaint);

    for (var point in points) {
      canvas.drawCircle(point, 8.0, Paint()..color = const Color(0xFF18639C).withAlpha(8));
      canvas.drawCircle(point, 4.0, dotPaint);
      canvas.drawCircle(point, 1.5, Paint()..color = const Color(0xFF27B0A0));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
