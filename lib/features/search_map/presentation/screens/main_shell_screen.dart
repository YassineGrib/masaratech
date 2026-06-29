import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/screens/profile_screen.dart';
import '../../../ticket/presentation/screens/digital_ticket_screen.dart';
import '../../../tracking/presentation/screens/live_tracking_screen.dart';
import 'search_map_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  // قائمة الصفحات الرئيسية المرتبطة بشريط التنقل
  final List<Widget> _pages = [
    SearchMapScreen(key: SearchMapScreen.globalKey),
    const DigitalTicketScreen(),
    const LiveTrackingScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // لتشغيل محتوى الصفحات خلف شريط التنقل العائم
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildFloatingBottomBar(),
    );
  }

  Widget _buildFloatingBottomBar() {
    return SafeArea(
      child: Container(
        height: 72,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16), // هوامش عائمة من كافة الجهات
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(24.0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, HugeIcons.strokeRoundedHome01, 'الرئيسية'),
            _buildNavItem(1, HugeIcons.strokeRoundedTicket01, 'تذاكري'),
            _buildNavItem(2, HugeIcons.strokeRoundedCompass01, 'التتبع'),
            _buildNavItem(3, HugeIcons.strokeRoundedUser02, 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, List<List<dynamic>> icon, String label) {
    final isSelected = _selectedIndex == index;
    const activeColor = AppTheme.primaryColor;
    final inactiveColor = AppTheme.textSecondaryColor.withAlpha(150);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (index == 0) {
            SearchMapScreen.globalKey.currentState?.resetSearchResults();
          }
          setState(() {
            _selectedIndex = index;
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // الأيقونة مع تغيير الحجم واللون حسب التحديد
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.only(bottom: 4.0),
              child: HugeIcon(
                icon: icon,
                color: isSelected ? activeColor : inactiveColor,
                size: isSelected ? 26.0 : 22.0,
              ),
            ),
            // النص أسفل الأيقونة
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            // نقطة المؤشر أسفل التبويب المحدد
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(top: 4),
              height: 4,
              width: isSelected ? 12 : 0,
              decoration: const BoxDecoration(
                color: AppTheme.oceanMist, // مؤشر بلون Ocean Mist المبهج
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
