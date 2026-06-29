import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:masaratech/core/theme/app_theme.dart';

enum NotificationCategory { all, trips, deals, general }

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final NotificationCategory category;
  final IconData icon;
  final Color iconColor;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.category,
    required this.icon,
    required this.iconColor,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory _selectedCategory = NotificationCategory.all;

  // قائمة التنبيهات الافتراضية
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: 'notif-1',
      title: 'تأكيد الحجز والدفع',
      body: 'تم تأكيد حجزك للرحلة TR-AI-909 من باتنة إلى الجزائر العاصمة بنجاح! رقم المقعد: 14. نتمنى لك رحلة ممتعة.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      category: NotificationCategory.trips,
      icon: Icons.confirmation_number_outlined,
      iconColor: AppTheme.oceanMist,
    ),
    NotificationItem(
      id: 'notif-2',
      title: 'انطلاق الحافلة',
      body: 'حافلة خط باتنة ⬅ الجزائر العاصمة تابعة لـ "سوجرال إكسبريس" انطلقت الآن! يمكنك تتبع مسارها وموقعها المباشر من شاشة التتبع.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      category: NotificationCategory.trips,
      icon: Icons.directions_bus_outlined,
      iconColor: AppTheme.primaryColor,
    ),
    NotificationItem(
      id: 'notif-3',
      title: 'تنبيه حركة المرور',
      body: 'تنبيه ذكي: احتمالية تأخر طفيف بمدخل ولاية البويرة بمعدل 15 دقيقة بسبب أعمال صيانة الطرق الجارية حالياً.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      category: NotificationCategory.general,
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.amber,
    ),
    NotificationItem(
      id: 'notif-4',
      title: 'عرض محدود: تخفيض اليوم',
      body: 'خصم ذكي تلقائي بقيمة 15% على رحلة قسنطينة ⬅ باتنة المغادرة بعد ساعتين! احجز مقعدك الآن بقيمة 850 د.ج فقط بدلاً من 1000 د.ج.',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      category: NotificationCategory.deals,
      icon: Icons.local_offer_outlined,
      iconColor: Colors.redAccent,
    ),
    NotificationItem(
      id: 'notif-5',
      title: 'أحوال الطقس لطريق السفر',
      body: 'حالة الطقس ممتازة على طول الطريق السيار شرق-غرب: مشمس ولطيف 28°م، سرعة الرياح مناسبة تماماً لقيادة آمنة.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      category: NotificationCategory.general,
      icon: Icons.wb_sunny_outlined,
      iconColor: Colors.orange,
    ),
  ];

  // فلترة قائمة التنبيهات حسب التبويب المحدد
  List<NotificationItem> get _filteredNotifications {
    if (_selectedCategory == NotificationCategory.all) {
      return _notifications;
    }
    return _notifications.where((n) => n.category == _selectedCategory).toList();
  }

  // مسح التنبيه الفردي بالسحب
  void _dismissNotification(String id) {
    setState(() {
      _notifications.removeWhere((item) => item.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم مسح التنبيه بنجاح',
          style: GoogleFonts.ibmPlexSansArabic(fontSize: 12),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // مسح جميع التنبيهات
  void _clearAllNotifications() {
    if (_notifications.isEmpty) return;
    setState(() {
      _notifications.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم إفراغ مركز التنبيهات بالكامل',
          style: GoogleFonts.ibmPlexSansArabic(fontSize: 12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // تمييز كل التنبيهات كمقروءة
  void _markAllAsRead() {
    setState(() {
      for (var item in _notifications) {
        item.isRead = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredNotifications;

    return Scaffold(
      backgroundColor: AppTheme.alabasterGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'مركز التنبيهات',
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_notifications.isNotEmpty) ...[
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'مقروء الكل',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppTheme.oceanMist,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              onPressed: _clearAllNotifications,
              tooltip: 'مسح الكل',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // 1. شريط الفلترة بالتبويبات الأفقية (Category Tabs Selector)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildCategoryChip('الكل', Icons.notifications_none_rounded, NotificationCategory.all),
                  _buildCategoryChip('الرحلات', Icons.confirmation_number_outlined, NotificationCategory.trips),
                  _buildCategoryChip('العروض', Icons.local_offer_outlined, NotificationCategory.deals),
                  _buildCategoryChip('العامة', Icons.warning_amber_rounded, NotificationCategory.general),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. قائمة التنبيهات التفاعلية القابلة للسحب
          Expanded(
            child: filteredList.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.startToEnd, // السحب لليمين (الاتجاه المناسب لـ RTL للحذف)
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.shade100.withAlpha(50),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        ),
                        onDismissed: (direction) => _dismissNotification(item.id),
                        child: _buildNotificationCard(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // بناء شريط تحديد الفئة
  Widget _buildCategoryChip(String label, IconData icon, NotificationCategory category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = category;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : AppTheme.alabasterGrey.withAlpha(150),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isSelected ? Colors.white : AppTheme.textSecondaryColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // بطاقة عرض التنبيه الفردية
  Widget _buildNotificationCard(NotificationItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isRead ? Colors.transparent : AppTheme.oceanMist.withAlpha(60),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            item.isRead = true;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الدائرة المضيئة الملونة للأيقونة حسب نوع التنبيه
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.iconColor.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: item.iconColor, size: 22),
              ),
              const SizedBox(width: 16),
              // تفاصيل التنبيه
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        // النقطة المضيئة الخضراء للتنبيه غير المقروء
                        if (!item.isRead)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppTheme.oceanMist,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.body,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 11,
                        color: AppTheme.textSecondaryColor,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // الوقت
                    Text(
                      _formatTimestamp(item.timestamp),
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 9,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // واجهة عند خلو مركز التنبيهات
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 48,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'مركز التنبيهات فارغ',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'لا توجد تنبيهات جديدة في هذه الفئة حالياً.',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 11,
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // تنسيق الوقت
  String _formatTimestamp(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ يوم';
  }
}
