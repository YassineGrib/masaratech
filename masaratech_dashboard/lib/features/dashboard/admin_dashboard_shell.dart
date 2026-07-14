import 'package:flutter/material.dart';
import '../../core/theme/dashboard_theme.dart';
import '../overview/overview_view.dart';
import '../trips/trips_view.dart';
import '../bookings/bookings_view.dart';
import '../settings/settings_view.dart';
import '../auth/admin_login_page.dart';

class AdminDashboardShell extends StatefulWidget {
  const AdminDashboardShell({super.key});

  @override
  State<AdminDashboardShell> createState() => _AdminDashboardShellState();
}

class _AdminDashboardShellState extends State<AdminDashboardShell> {
  int _selectedIndex = 0;

  final List<Widget> _views = const [
    OverviewView(),
    TripsView(),
    BookingsView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 1. القائمة الجانبية (Sidebar) في الجهة اليمنى
          _buildSidebar(),

          // خط فاصل عمودي
          Container(width: 1, color: Colors.grey.shade300),

          // 2. المحتوى الرئيسي
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // شريط الأدوات العلوي (Header)
                _buildHeader(),
                
                // عرض الصفحة المحددة
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _views[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // لوجو المنصة وعنوانها في الأعلى
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: DashboardTheme.oceanMist.withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: DashboardTheme.oceanMist,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مساراتك',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: DashboardTheme.yaleBlue,
                      ),
                    ),
                    Text(
                      'لوحة التحكم الإدارية',
                      style: TextStyle(
                        fontSize: 10,
                        color: DashboardTheme.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          const SizedBox(height: 16),

          // عناصر القائمة التنقلية
          _buildSidebarItem(0, 'نظرة عامة والإحصائيات', Icons.dashboard_rounded),
          _buildSidebarItem(1, 'إدارة خطوط النقل والرحلات', Icons.alt_route_rounded),
          _buildSidebarItem(2, 'المدفوعات والعمولات', Icons.account_balance_wallet_rounded),
          _buildSidebarItem(3, 'إعدادات النظام والعمولة', Icons.settings_rounded),

          const Spacer(),

          // زر تسجيل الخروج
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: InkWell(
              onTap: () {
                AuthState.isAuthenticated = false;
                Navigator.pushReplacementNamed(context, '/');
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // معلومات المشغل الحالي في الأسفل
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: DashboardTheme.alabasterGrey.withAlpha(127),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage('assets/avatars/avatar_male.png'),
                    backgroundColor: DashboardTheme.alabasterGrey,
                  ),
                  SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ياسين غريب',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: DashboardTheme.yaleBlue,
                        ),
                      ),
                      Text(
                        'مدير المنصة (Admin)',
                        style: TextStyle(
                          fontSize: 10,
                          color: DashboardTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, String title, IconData icon) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: isSelected ? DashboardTheme.yaleBlue.withAlpha(25) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // مؤشر نشط صغير رأسي
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 4 : 0,
                height: 16,
                decoration: BoxDecoration(
                  color: DashboardTheme.oceanMist,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: isSelected ? 10 : 0),
              Icon(
                icon,
                color: isSelected ? DashboardTheme.yaleBlue : DashboardTheme.textSecondaryColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? DashboardTheme.yaleBlue : DashboardTheme.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Text(
            _getHeaderTitle(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: DashboardTheme.yaleBlue,
            ),
          ),
          const Spacer(),
          // حالة الاتصال
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: DashboardTheme.oceanMist.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 8, color: DashboardTheme.oceanMist),
                SizedBox(width: 6),
                Text(
                  'متصل بقاعدة البيانات حياً',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: DashboardTheme.oceanMist,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getHeaderTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'نظرة عامة على النظام والإحصائيات الحية';
      case 1:
        return 'إدارة خطوط النقل والرحلات الوطنية';
      case 2:
        return 'مراقبة المعاملات المالية وعمولة المنصة';
      case 3:
        return 'إعدادات المنصة ونسب الاستقطاع المالي';
      default:
        return 'مساراتك';
    }
  }
}
