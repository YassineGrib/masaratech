import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/dashboard_theme.dart';

class OverviewView extends StatefulWidget {
  const OverviewView({super.key});

  @override
  State<OverviewView> createState() => _OverviewViewState();
}

class _OverviewViewState extends State<OverviewView> {
  int _totalUsers = 0;
  int _totalBookings = 0;
  double _totalRevenue = 0.0;
  double _commissionRate = 10.0; // %10 افتراضياً
  double _totalCommission = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. جلب إعدادات العمولة
      final configDoc = await FirebaseFirestore.instance.collection('settings').doc('app_config').get();
      if (configDoc.exists && configDoc.data() != null) {
        _commissionRate = (configDoc.data()!['commissionRate'] as num?)?.toDouble() ?? 10.0;
      }

      // 2. جلب عدد المستخدمين
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
      _totalUsers = usersSnapshot.docs.length;

      // 3. جلب جميع الحجوزات باستخدام collectionGroup لحساب الإيرادات والأرباح
      final bookingsSnapshot = await FirebaseFirestore.instance.collectionGroup('my_bookings').get();
      _totalBookings = bookingsSnapshot.docs.length;

      double revenueSum = 0.0;
      for (var doc in bookingsSnapshot.docs) {
        revenueSum += (doc.data()['pricePaid'] as num?)?.toDouble() ?? 0.0;
      }

      _totalRevenue = revenueSum;
      _totalCommission = _totalRevenue * (_commissionRate / 100);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading dashboard overview: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: DashboardTheme.yaleBlue),
      );
    }

    final totalRevenueFormatted = _totalRevenue.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    final totalCommissionFormatted = _totalCommission.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    return Scaffold(
      backgroundColor: DashboardTheme.alabasterGrey,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // صف بطاقات الإحصائيات الأربع (Stats Bento Grid)
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'إجمالي المستخدمين والعملاء',
                    '$_totalUsers مستخدم',
                    Icons.people_alt_rounded,
                    DashboardTheme.yaleBlue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'إجمالي التذاكر والحجوزات',
                    '$_totalBookings حجز',
                    Icons.confirmation_num_rounded,
                    DashboardTheme.balticBlue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'إجمالي مبيعات التذاكر',
                    '$totalRevenueFormatted د.ج',
                    Icons.monetization_on_rounded,
                    DashboardTheme.darkCyan,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'أرباح المنصة (العمولة: $_commissionRate%)',
                    '$totalCommissionFormatted د.ج',
                    Icons.account_balance_wallet_rounded,
                    DashboardTheme.oceanMist,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // نظرة تحليلية ورسوميات مبسطة
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      side: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'حالة التدفقات المالية للعمولة',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: DashboardTheme.yaleBlue,
                                ),
                              ),
                              Icon(Icons.trending_up, color: DashboardTheme.oceanMist),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 200,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: DashboardTheme.oceanMist.withAlpha(5),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: DashboardTheme.oceanMist.withAlpha(25)),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                                    child: CustomPaint(
                                      painter: PremiumTrendPainter(),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 16,
                                  top: 16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: DashboardTheme.oceanMist.withAlpha(30),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      '+24% هذا الأسبوع',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: DashboardTheme.oceanMist,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 1,
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      side: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'نسب استقطاع العمولة الحالية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: DashboardTheme.yaleBlue,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCommissionRow('عمولة المنصة من سعر التذكرة', '$_commissionRate%'),
                          const Divider(height: 24),
                          _buildCommissionRow('رسوم معالجة الدفع الإلكتروني', '1.5%'),
                          const Divider(height: 24),
                          _buildCommissionRow('ضريبة القيمة المضافة (VAT)', '0.0% (معفاة حالياً)'),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _fetchStats,
                            icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
                            label: const Text(
                              'تحديث الإحصائيات',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: DashboardTheme.yaleBlue,
                              minimumSize: const Size(double.infinity, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: DashboardTheme.textSecondaryColor,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: color.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommissionRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: DashboardTheme.textSecondaryColor),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: DashboardTheme.yaleBlue,
          ),
        ),
      ],
    );
  }
}

class PremiumTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DashboardTheme.oceanMist
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          DashboardTheme.oceanMist.withAlpha(80),
          DashboardTheme.oceanMist.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final points = [
      Offset(0, size.height * 0.8),
      Offset(size.width * 0.15, size.height * 0.75),
      Offset(size.width * 0.3, size.height * 0.45),
      Offset(size.width * 0.45, size.height * 0.6),
      Offset(size.width * 0.6, size.height * 0.3),
      Offset(size.width * 0.75, size.height * 0.5),
      Offset(size.width * 0.9, size.height * 0.2),
      Offset(size.width, size.height * 0.15),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final xc = (p1.dx + p2.dx) / 2;
      final yc = (p1.dy + p2.dy) / 2;
      path.quadraticBezierTo(p1.dx, p1.dy, xc, yc);
    }
    path.lineTo(points.last.dx, points.last.dy);

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = DashboardTheme.oceanMist
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (var pt in points) {
      canvas.drawCircle(pt, 5.0, dotPaint);
      canvas.drawCircle(pt, 5.0, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
