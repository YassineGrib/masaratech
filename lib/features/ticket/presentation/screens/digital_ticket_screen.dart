import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:masaratech/core/theme/app_theme.dart';

class DigitalTicketScreen extends StatefulWidget {
  const DigitalTicketScreen({super.key});

  @override
  State<DigitalTicketScreen> createState() => _DigitalTicketScreenState();
}

class _DigitalTicketScreenState extends State<DigitalTicketScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _activeTickets = [];
  List<Map<String, dynamic>> _archivedTickets = [];

  // بطاقات التذاكر التي يتم توسيعها حالياً (تخزين الـ ID الخاص بكل كارت ممتد)
  final Set<String> _expandedTicketIds = {};

  @override
  void initState() {
    super.initState();
    _fetchTickets();
  }

  Future<void> _seedDefaultTickets(String uid) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('my_bookings');

    final snapshot = await ref.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      return; // Already seeded or has bookings
    }

    final mockBookings = [
      {
        'bookingId': 'BK-789215',
        'tripId': 'TR-101',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '06:00',
        'arrivalTime': '11:30',
        'duration': '5س و 30د',
        'tripDate': DateTime.now().toIso8601String().substring(0, 10),
        'busType': 'حافلة VIP مكيفة - إنترنت مجاني',
        'pricePaid': 1200.0,
        'paymentMethod': 'Edahabia (الذهبية)',
        'cardholderName': 'ياسين غريب',
        'maskedCardNumber': '6280 **** **** 4892',
        'seatNumber': 'مقعد 14',
        'busCondition': 'ممتازة (شبه جديدة)',
        'driverName': 'عمي أحمد الباتني',
        'driverRating': 4.9,
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'bookingId': 'BK-456102',
        'tripId': 'TR-401',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'بسكرة (محطة الزيبان)',
        'departureTime': '09:00',
        'arrivalTime': '10:45',
        'duration': '1س و 45د',
        'tripDate': DateTime.now().add(const Duration(days: 1)).toIso8601String().substring(0, 10),
        'busType': 'حافلة VIP مكيفة فائقة السرعة',
        'pricePaid': 400.0,
        'paymentMethod': 'CIB (البنكية)',
        'cardholderName': 'ياسين غريب',
        'maskedCardNumber': '6081 **** **** 7104',
        'seatNumber': 'مقعد 08',
        'busCondition': 'ممتازة',
        'driverName': 'خالد مكي',
        'driverRating': 4.8,
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': false,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'bookingId': 'BK-102948',
        'tripId': 'TR-202',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'قسنطينة (محطة قدور بلقاسم)',
        'departureTime': '11:00',
        'arrivalTime': '12:30',
        'duration': '1س و 30د',
        'tripDate': '2026-06-25',
        'busType': 'حافلة مكيفة حديثة',
        'pricePaid': 450.0,
        'paymentMethod': 'Edahabia (الذهبية)',
        'cardholderName': 'ياسين غريب',
        'maskedCardNumber': '6280 **** **** 4892',
        'seatNumber': 'مقعد 23',
        'busCondition': 'جيدة جداً',
        'driverName': 'عبد القادر بن عيسى',
        'driverRating': 4.6,
        'hasWifi': true,
        'hasTv': false,
        'stopsForRest': false,
        'createdAt': FieldValue.serverTimestamp(),
      }
    ];

    final batch = FirebaseFirestore.instance.batch();
    for (var booking in mockBookings) {
      final docRef = ref.doc(booking['bookingId'] as String);
      batch.set(docRef, booking);
    }
    await batch.commit();
  }

  // جلب التذاكر من Firestore
  Future<void> _fetchTickets() async {
    setState(() {
      _isLoading = true;
      _activeTickets = [];
      _archivedTickets = [];
    });

    final user = FirebaseAuth.instance.currentUser;
    List<Map<String, dynamic>> fetchedList = [];

    if (user != null) {
      try {
        // بذر الحجوزات الافتراضية أولاً في حال عدم وجود أي حجوزات
        await _seedDefaultTickets(user.uid);

        // جلب الحجوزات من Firestore بدون orderBy لمنع مشاكل الفهرسة (Indexing)
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('my_bookings')
            .get();

        for (var doc in snapshot.docs) {
          fetchedList.add(doc.data());
        }

        // فرز الحجوزات محلياً حسب تاريخ الرحلة تنازلياً
        fetchedList.sort((a, b) {
          final aDate = a['tripDate']?.toString() ?? '';
          final bDate = b['tripDate']?.toString() ?? '';
          return bDate.compareTo(aDate);
        });
      } catch (e) {
        debugPrint('Error fetching from firestore: $e');
      }
    }

    // فرز وتصنيف التذاكر بناءً على تاريخ المغادرة
    final now = DateTime.now();
    final todayStr = now.toIso8601String().substring(0, 10);

    for (var ticket in fetchedList) {
      final tripDateStr = ticket['tripDate'] ?? todayStr;
      final isPast = tripDateStr.compareTo(todayStr) < 0;

      if (isPast) {
        _archivedTickets.add(ticket);
      } else {
        _activeTickets.add(ticket);
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // التبديل بين توسيع وانكماش تذكرة معينة
  void _toggleExpand(String bookingId) {
    setState(() {
      if (_expandedTicketIds.contains(bookingId)) {
        _expandedTicketIds.remove(bookingId);
      } else {
        _expandedTicketIds.add(bookingId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.alabasterGrey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'تذاكري الرقمية',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: AppTheme.primaryColor),
              onPressed: _fetchTickets,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.oceanMist),
            )
          : RefreshIndicator(
              onRefresh: _fetchTickets,
              color: AppTheme.oceanMist,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100), // هوامش كافية لتفادي التداخل مع الناف بار السفلي
                children: [
                  // القسم الأول: التذاكر الحالية
                  _buildSectionHeader('التذاكر الحالية', Icons.confirmation_number_outlined),
                  const SizedBox(height: 12),
                  if (_activeTickets.isEmpty)
                    _buildEmptyState('لا توجد تذاكر نشطة حالياً')
                  else
                    ..._activeTickets.map((t) => _buildTicketCard(t, isActive: true)),

                  const SizedBox(height: 28),

                  // القسم الثاني: أرشيف التذاكر المنتهية
                  _buildSectionHeader('أرشيف التذاكر السابقة', Icons.archive_outlined),
                  const SizedBox(height: 12),
                  if (_archivedTickets.isEmpty)
                    _buildEmptyState('الأرشيف فارغ')
                  else
                    ..._archivedTickets.map((t) => _buildTicketCard(t, isActive: false)),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
      ),
    );
  }

  // بناء بطاقة التذكرة التفاعلية المستوحاة من الصورة المرجعية المرفقة
  Widget _buildTicketCard(Map<String, dynamic> ticket, {required bool isActive}) {
    final bookingId = ticket['bookingId'] ?? 'BK-000000';
    final isExpanded = _expandedTicketIds.contains(bookingId);
    
    // تحديد لون الرأسية حسب طريقة الدفع
    final isEdahabia = (ticket['paymentMethod'] ?? '').contains('Edahabia');
    final headerGradient = isEdahabia
        ? const LinearGradient(colors: [Color(0xFFE5A93C), Color(0xFFF1C40F)]) // أصفر/ذهبي للذهبية
        : const LinearGradient(colors: [AppTheme.primaryColor, AppTheme.secondaryColor]); // أزرق لـ CIB
        
    final seatStr = ticket['seatNumber'] ?? 'مقعد 12';
    final formattedDate = ticket['tripDate'] ?? '2026-06-29';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isActive ? 15 : 5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.0),
        child: Opacity(
          opacity: isActive ? 1.0 : 0.7, // جعل الأرشيف باهتاً قليلاً
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. الرأسية الملونة للبطاقة (Salmon/Gold/Blue) لعرض كود التذكرة
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: headerGradient,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bookingId,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(60),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isEdahabia ? 'الذهبية' : 'CIB',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. الجزء الرئيسي للتذكرة (توقيت ومحطات الانطلاق والوصول وخط المسار)
              InkWell(
                onTap: () => _toggleExpand(bookingId),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // محطة ووقت الانطلاق (على اليمين في RTL)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ticket['departureTime'] ?? '06:00',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (ticket['origin'] ?? '').toString().split('(').first.trim(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimaryColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // خط التوقيت والربط في المنتصف
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  ticket['duration'] ?? '5س و 30د',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textSecondaryColor.withAlpha(150),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.oceanMist,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(
                                        thickness: 1.5,
                                        color: AppTheme.alabasterGrey,
                                      ),
                                    ),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // محطة ووقت الوصول (على اليسار في RTL)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  ticket['arrivalTime'] ?? '11:30',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (ticket['destination'] ?? '').toString().split('(').first.trim(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimaryColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const Divider(height: 1, thickness: 0.5),
                      const SizedBox(height: 16),

                      // سطر المعلومات الفرعية (التاريخ والمقاعد والمسافر)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'تاريخ الرحلة البرية',
                                style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 9),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'المسافر المعتمد',
                                style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 9),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ticket['cardholderName'] ?? 'ياسين غريب',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.oceanMist.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              seatStr,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.oceanMist,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // مؤشر سهم ناعم للإشارة إلى التمدد
                      const SizedBox(height: 8),
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppTheme.secondaryColor.withAlpha(150),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

              // 3. الجزء القابل للتمدد (Expanded Content)
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Container(
                  color: AppTheme.alabasterGrey.withAlpha(50),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1, thickness: 0.5),
                      const SizedBox(height: 16),

                      // معلومات السائق والحافلة
                      Row(
                        children: [
                          const Icon(Icons.person_pin, size: 16, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          const Text(
                            'السائق المسؤول:',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                          ),
                          const Spacer(),
                          Text(
                            ticket['driverName'] ?? 'عمي أحمد الباتني',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha(30),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 10),
                                const SizedBox(width: 2),
                                Text(
                                  (ticket['driverRating'] ?? 4.8).toString(),
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.amber),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.directions_bus, size: 16, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          const Text(
                            'حالة ونوع الحافلة:',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                          ),
                          const Spacer(),
                          Text(
                            ticket['busCondition'] ?? 'ممتازة',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.oceanMist),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.payment, size: 16, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          const Text(
                            'التكلفة الكلية المدفوعة:',
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                          ),
                          const Spacer(),
                          Text(
                            '${(ticket['pricePaid'] ?? 1200.0).toInt()} د.ج',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),

                      // رمز QR المدمج المحاكي للتذكرة الذكية
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.qr_code_2, size: 140, color: AppTheme.primaryColor),
                              const SizedBox(height: 8),
                              Text(
                                'تذكرة مشفرة - سوجرال إكسبريس',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.textSecondaryColor.withAlpha(180),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // أزرار العمليات (حفظ التذكرة وتتبع الحافلة)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم حفظ التذكرة ورمز الـ QR في معرض الصور بنجاح.'),
                                    backgroundColor: AppTheme.oceanMist,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.download, size: 16),
                              label: const Text('حفظ التذكرة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryColor,
                                side: const BorderSide(color: AppTheme.primaryColor),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (isActive)
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _showSimulatedTrackingDialog(context, ticket);
                                },
                                icon: const Icon(Icons.map, size: 16, color: Colors.white),
                                label: const Text('تتبع الحافلة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.oceanMist,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // محاكاة تتبع الحافلة عبر نافذة منبثقة تفاعلية للـ GPS والسرعة
  void _showSimulatedTrackingDialog(BuildContext context, Map<String, dynamic> ticket) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.alabasterGrey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.directions_run, color: AppTheme.oceanMist),
                  SizedBox(width: 8),
                  Text(
                    'تتبع الحافلة المباشر GPS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'الرحلة من ${(ticket['origin'] ?? '').toString().split('(').first} إلى ${(ticket['destination'] ?? '').toString().split('(').first}.',
                style: const TextStyle(fontSize: 13, color: AppTheme.textPrimaryColor),
              ),
              const SizedBox(height: 20),
              
              // تمثيل محاكى لمخطط المسار البري الحالي للرحلة
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.alabasterGrey.withAlpha(80),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('السرعة الحالية', style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryColor)),
                        Text('85 كم/ساعة', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('الوقت المتبقي للوصول', style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryColor)),
                        Text('45 دقيقة', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.oceanMist)),
                      ],
                    ),
                    SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: 0.75, // تمثيل لقطع الحافلة لـ 75% من الطريق
                      color: AppTheme.oceanMist,
                      backgroundColor: AppTheme.alabasterGrey,
                    ),
                    SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('جاري الاقتراب من محطة الوصول النهائية...', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('حسناً', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }
}
