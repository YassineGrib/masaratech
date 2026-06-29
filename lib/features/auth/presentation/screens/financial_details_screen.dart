import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class FinancialDetailsScreen extends StatelessWidget {
  const FinancialDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'التفاصيل المالية والمشتريات',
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
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. قسم الإحصائيات المالية العلوية
              _buildStatsRow(),
              const SizedBox(height: 24),

              // 2. قسم البطاقات المستعملة
              _buildSectionHeader('البطاقات المستعملة في الدفق'),
              const SizedBox(height: 12),
              _buildCardsHorizontalList(),
              const SizedBox(height: 24),

              // 3. سجل المشتريات والمعاملات المالية
              _buildSectionHeader('سجل معاملات الشراء'),
              const SizedBox(height: 12),
              _buildTransactionsList(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // عنوان القسم بنسق متطابق مع الهوية
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.ibmPlexSansArabic(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryColor,
      ),
    );
  }

  // صف الإحصائيات المالية
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            'إجمالي المصاريف',
            '4,500 د.ج',
            AppTheme.oceanMist,
            HugeIcons.strokeRoundedCoinsDollar,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            'التوفير الذكي',
            '350 د.ج',
            AppTheme.secondaryColor,
            HugeIcons.strokeRoundedDiscount,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            'التذاكر المحجوزة',
            '14 تذكرة',
            AppTheme.primaryColor,
            HugeIcons.strokeRoundedTicket01,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String title, String value, Color color, List<List<dynamic>> icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: HugeIcon(
              icon: icon,
              color: color,
              size: 20.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 10,
              color: AppTheme.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // قائمة أفقية للبطاقات المستعملة في الدفع تحاكي البطاقات الحقيقية
  Widget _buildCardsHorizontalList() {
    return SizedBox(
      height: 150,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          // البطاقة الذهبية لبريد الجزائر
          _buildPaymentCard(
            cardType: 'البطاقة الذهبية',
            cardNumber: '**** **** **** 4912',
            cardHolder: 'ياسين غريب',
            expiry: '08/29',
            gradientColors: [
              const Color(0xFFD4AF37), // ذهبي
              const Color(0xFF8C7853), // ذهبي برونزي داكن
            ],
            logoIcon: Icons.payment,
          ),
          const SizedBox(width: 16),
          // بطاقة CIB البنكية
          _buildPaymentCard(
            cardType: 'بطاقة بنكية CIB',
            cardNumber: '**** **** **** 8823',
            cardHolder: 'ياسين غريب',
            expiry: '12/28',
            gradientColors: [
              AppTheme.primaryColor,
              AppTheme.secondaryColor.withAlpha(200),
            ],
            logoIcon: Icons.credit_card_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard({
    required String cardType,
    required String cardNumber,
    required String cardHolder,
    required String expiry,
    required List<Color> gradientColors,
    required IconData logoIcon,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withAlpha(80),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cardType,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Icon(logoIcon, color: Colors.white, size: 20),
            ],
          ),
          Text(
            cardNumber,
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white.withAlpha(220),
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'حامل البطاقة',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white60,
                      fontSize: 8,
                    ),
                  ),
                  Text(
                    cardHolder,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تاريخ الصلاحية',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white60,
                      fontSize: 8,
                    ),
                  ),
                  Text(
                    expiry,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // سجل معاملات الشراء بالتفاصيل الكاملة
  Widget _buildTransactionsList() {
    final List<Map<String, dynamic>> transactions = [
      {
        'route': 'باتنة - الجزائر العاصمة',
        'date': '29 يونيو 2026 • 13:30',
        'price': '1,200 د.ج',
        'card': 'البطاقة الذهبية',
        'bus': 'سوجرال إكسبريس',
      },
      {
        'route': 'قسنطينة - باتنة',
        'date': '22 يونيو 2026 • 09:00',
        'price': '850 د.ج',
        'card': 'بطاقة بنكية CIB',
        'bus': 'سوجرال إكسبريس',
      },
      {
        'route': 'باتنة - بسكرة',
        'date': '15 يونيو 2026 • 07:30',
        'price': '650 د.ج',
        'card': 'البطاقة الذهبية',
        'bus': 'سوجرال إكسبريس',
      },
      {
        'route': 'الجزائر العاصمة - باتنة',
        'date': '02 يونيو 2026 • 15:00',
        'price': '1,800 د.ج',
        'card': 'بطاقة بنكية CIB',
        'bus': 'سوجرال إكسبريس',
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(6),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // أيقونة حافلة للإشارة للمعاملة بنجاح
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withAlpha(15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              // تفاصيل الخط والتاريخ والبطاقة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx['route'],
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tx['date'],
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 10,
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.payment, size: 10, color: AppTheme.secondaryColor),
                        const SizedBox(width: 4),
                        Text(
                          tx['card'],
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 9,
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // القيمة المالية وحالة المعاملة
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    tx['price'],
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.oceanMist,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9), // أخضر خفيف للمدفوع بنجاح
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check, size: 8, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(
                          'مكتملة',
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 9,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
