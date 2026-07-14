import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/mock_search_data.dart'; // فصل البيانات والـ Seed data
import 'payment_screen.dart';
import '../widgets/ai_assistant_sheet.dart';
import 'notifications_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class SearchMapScreen extends StatefulWidget {
  const SearchMapScreen({super.key});

  static final GlobalKey<SearchMapScreenState> globalKey = GlobalKey<SearchMapScreenState>();

  @override
  State<SearchMapScreen> createState() => SearchMapScreenState();
}

class SearchMapScreenState extends State<SearchMapScreen> {
  final _originController = TextEditingController(text: 'باتنة (محطة مسافرين وسط المدينة)');
  final _destinationController = TextEditingController(text: 'الجزائر العاصمة (محطة خروبة البرية)');
  final _mainSearchController = TextEditingController();

  final FocusNode _originFocusNode = FocusNode();
  final FocusNode _destinationFocusNode = FocusNode();
  final FocusNode _mainSearchFocusNode = FocusNode();

  DateTime _selectedDate = DateTime.now();
  int _passengerCount = 1;
  bool _isLocating = false;
  bool _showResults = false;

  String? _activeSearchField;
  List<String> _filteredSuggestions = [];
  StreamSubscription? _userSub;
  String _userGender = 'ذكر';
  List<MockTrip> _firestoreTrips = [];
  bool _isLoadingTrips = false;

  @override
  void initState() {
    super.initState();
    _originFocusNode.addListener(_onFocusChange);
    _destinationFocusNode.addListener(_onFocusChange);
    _mainSearchFocusNode.addListener(_onFocusChange);

    _originController.addListener(() => _filterCities(_originController.text, 'origin'));
    _destinationController.addListener(() => _filterCities(_destinationController.text, 'destination'));
    _mainSearchController.addListener(() => _filterCities(_mainSearchController.text, 'main'));

    // الاستماع الفوري لتعديلات ملف المستخدم لتحديث الصورة الشخصية والاسم ديناميكياً
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _userSub = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data()!;
          if (mounted) {
            setState(() {
              _userGender = data['gender'] ?? 'ذكر';
            });
          }
        }
      });
    }

    // بذر وتنزيل مسارات الرحلات ديناميكياً من قاعدة البيانات Firestore
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    if (!mounted) return;
    setState(() {
      _isLoadingTrips = true;
    });

    try {
      // بذر البيانات أولاً في حال خلو قاعدة البيانات
      await MockSearchData.seedTripsToFirestore();

      // جلب البيانات من Firestore
      final snapshot = await FirebaseFirestore.instance.collection('trips').get();
      final trips = snapshot.docs
          .map((doc) => MockTrip.fromMap(doc.data()))
          .toList();

      if (mounted) {
        setState(() {
          _firestoreTrips = trips;
          _isLoadingTrips = false;
        });
      }
    } catch (e) {
      debugPrint('خطأ أثناء تحميل المسارات من Firestore: $e');
      if (mounted) {
        setState(() {
          _isLoadingTrips = false;
        });
      }
    }
  }


  void _onFocusChange() {
    setState(() {
      if (_originFocusNode.hasFocus) {
        _activeSearchField = 'origin';
        _filterCities(_originController.text, 'origin');
      } else if (_destinationFocusNode.hasFocus) {
        _activeSearchField = 'destination';
        _filterCities(_destinationController.text, 'destination');
      } else if (_mainSearchFocusNode.hasFocus) {
        _activeSearchField = 'main';
        _filterCities(_mainSearchController.text, 'main');
      } else {
        // تأخير خفيف لإتاحة فرصة الضغط على عناصر القائمة المقترحة
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && !_originFocusNode.hasFocus && !_destinationFocusNode.hasFocus && !_mainSearchFocusNode.hasFocus) {
            setState(() {
              _activeSearchField = null;
              _filteredSuggestions.clear();
            });
          }
        });
      }
    });
  }

  void _filterCities(String query, String field) {
    if (query.isEmpty) {
      setState(() {
        _filteredSuggestions = MockSearchData.algerianCities.map((c) => c['ar']!).toList();
      });
      return;
    }

    final String lowerQuery = query.toLowerCase();
    setState(() {
      _filteredSuggestions = MockSearchData.algerianCities.where((city) {
        final String ar = city['ar']!.toLowerCase();
        final String en = city['en']!.toLowerCase();
        return ar.contains(lowerQuery) || en.contains(lowerQuery);
      }).map((city) => city['ar']!).toList();
    });
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _mainSearchController.dispose();
    _originFocusNode.dispose();
    _destinationFocusNode.dispose();
    _mainSearchFocusNode.dispose();
    _userSub?.cancel();
    super.dispose();
  }

  // محاكاة تحديد الموقع عبر GPS
  Future<void> _simulateGPS() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() {
        _isLocating = false;
        _originController.text = 'باتنة (محطة مسافرين وسط المدينة)';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم تحديد موقعك الحالي: محطة مسافرين باتنة',
            style: TextStyle(),
          ),
          backgroundColor: AppTheme.oceanMist,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // اختيار التاريخ تفاعلياً
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      locale: const Locale('ar', 'DZ'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimaryColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.secondaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // اختيار عدد المسافرين تفاعلياً عبر Bottom Sheet
  void _showPassengerPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedUser02,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'تحديد عدد المسافرين',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يمكنك اختيار حتى 6 مسافرين للحجز الجماعي للعائلات والمجموعات.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondaryColor.withAlpha(180),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'عدد التذاكر / المقاعد',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimaryColor,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _passengerCount > 1
                                ? () {
                                    setModalState(() {
                                      _passengerCount--;
                                    });
                                    setState(() {});
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: AppTheme.secondaryColor,
                            iconSize: 32,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              '$_passengerCount',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _passengerCount < 6
                                ? () {
                                    setModalState(() {
                                      _passengerCount++;
                                    });
                                    setState(() {});
                                  }
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: AppTheme.secondaryColor,
                            iconSize: 32,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'تأكيد الاختيار',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // فلترة وعرض نتائج البحث من الـ Seed Data وقاعدة البيانات Firestore
  List<MockTrip> _getSearchResults() {
    final originText = _originController.text.trim();
    final destText = _destinationController.text.trim();

    // جلب البيانات من القائمة المحلية المسترجعة من Firestore، وإذا كانت فارغة نقوم بالتراجع التلقائي للبيانات المرفقة بالتطبيق
    final sourceTrips = _firestoreTrips.isNotEmpty ? _firestoreTrips : MockSearchData.mockTrips;

    final matched = sourceTrips.where((trip) {
      final tripOrigin = trip.origin.toLowerCase();
      final tripDest = trip.destination.toLowerCase();
      return tripOrigin.contains(originText.toLowerCase()) && 
             tripDest.contains(destText.toLowerCase());
    }).toList();

    if (matched.isEmpty) {
      // مطابقة مرنة للولايات القريبة كبديل في حال عدم مطابقة محطات محددة
      return sourceTrips.where((trip) {
        return trip.origin.toLowerCase().contains(originText.toLowerCase()) ||
               trip.destination.toLowerCase().contains(destText.toLowerCase());
      }).toList();
    }

    return matched;
  }

  String _formatArabicDate(DateTime date) {
    final List<String> weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    final String dayName = weekdays[date.weekday - 1];
    final int day = date.day;
    final String monthName = _getArabicMonthName(date.month);
    return '$dayName، $day $monthName';
  }

  String _getArabicMonthName(int month) {
    switch (month) {
      case 1: return 'جانفي';
      case 2: return 'فيفري';
      case 3: return 'مارس';
      case 4: return 'أفريل';
      case 5: return 'ماي';
      case 6: return 'جوان';
      case 7: return 'جويلية';
      case 8: return 'أوت';
      case 9: return 'سبتمبر';
      case 10: return 'أكتوبر';
      case 11: return 'نوفمبر';
      case 12: return 'ديسمبر';
      default: return '';
    }
  }

  void resetSearchResults() {
    if (mounted) {
      setState(() {
        _showResults = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showResults,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _showResults) {
          setState(() {
            _showResults = false;
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              _buildProfileHeader(context),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_showResults) ...[
                        _buildSearchResultsView(),
                      ] else ...[
                        _buildMockMapZone(),
                        const SizedBox(height: 20),
                        _buildSearchCard(),
                      ],
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    if (_showResults) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Row(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _showResults = false;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back, // سهم الرجوع الموجه لليمين في واجهات RTL
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'نتائج البحث عن رحلات',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    _userGender == 'أنثى'
                        ? 'assets/avatars/avatar_female.png'
                        : 'assets/avatars/avatar_male.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.person, color: AppTheme.primaryColor);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'مرحباً بك، ',
                        style: TextStyle(
                          color: AppTheme.textSecondaryColor.withAlpha(200),
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        FirebaseAuth.instance.currentUser?.displayName ?? 'ياسين غريب',
                        style: const TextStyle(
                          color: AppTheme.textPrimaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'باتنة، الجزائر',
                    style: TextStyle(
                      color: AppTheme.textSecondaryColor.withAlpha(150),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedNotification01,
                        color: AppTheme.primaryColor,
                        size: 24.0,
                      ),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMockMapZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // شريط المساعد الذكي العرضي الجديد المميز
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const AIAssistantSheet(),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 14.0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE1F5F2), // لون متميز وناعم يناسب طابع Ocean Mist
              borderRadius: const BorderRadius.all(Radius.circular(20.0)),
              border: Border.all(color: AppTheme.oceanMist.withAlpha(120), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.oceanMist.withAlpha(20),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome, // أيقونة النجوم اللامعة لـ AI (بدلاً من العقل)
                  color: AppTheme.oceanMist,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'مساعدك الذكي (مساراتك AI) • استعلم لحظياً',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: const BoxDecoration(
                    color: AppTheme.oceanMist,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    'تفاعل',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(20.0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppTheme.textSecondaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _mainSearchController,
                  focusNode: _mainSearchFocusNode,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن محطة أو وجهة...',
                    hintStyle: TextStyle(
                      color: AppTheme.textSecondaryColor.withAlpha(150),
                      fontSize: 13,
                    ),
                    filled: false, // استثناء شريط البحث من لون التعبئة الرمادي الخلفي
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                onPressed: _simulateGPS,
                icon: _isLocating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.primaryColor,
                        ),
                      )
                    : const HugeIcon(
                        icon: HugeIcons.strokeRoundedLocation01,
                        color: AppTheme.primaryColor,
                        size: 20.0,
                      ),
              ),
            ],
          ),
        ),
        _buildSuggestionsList('main'),
      ],
    );
  }

  Widget _buildSearchCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedDirections01,
                  color: AppTheme.primaryColor,
                  size: 20.0,
                ),
                const SizedBox(width: 8),
                Text(
                  'تحديد مسار الرحلة',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.primaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // حقل "نقطة الانطلاق"
            TextFormField(
              controller: _originController,
              focusNode: _originFocusNode,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'نقطة الانطلاق (من)',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedLocation01,
                    color: AppTheme.oceanMist,
                    size: 20.0,
                  ),
                ),
              ),
            ),
            _buildSuggestionsList('origin'),
            const SizedBox(height: 12),

            // حقل "نقطة الوصول"
            TextFormField(
              controller: _destinationController,
              focusNode: _destinationFocusNode,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'نقطة النهاية والوصول (إلى)',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedLocation01,
                    color: AppTheme.primaryColor,
                    size: 20.0,
                  ),
                ),
              ),
            ),
            _buildSuggestionsList('destination'),
            const SizedBox(height: 16),

            // كبسولات الاختيار السريع (التاريخ والركاب)
            Row(
              children: [
                // كبسولة التاريخ
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor.withAlpha(100),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedCalendar02,
                            color: AppTheme.primaryColor,
                            size: 20.0,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _formatArabicDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 12, 
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // كبسولة الركاب
                Expanded(
                  child: InkWell(
                    onTap: () => _showPassengerPicker(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor.withAlpha(100),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedUser02,
                            color: AppTheme.primaryColor,
                            size: 20.0,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$_passengerCount مسافر',
                            style: const TextStyle(
                              fontSize: 12, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // زر البحث الرئيسي
            ElevatedButton(
              onPressed: () {
                if (_originController.text.trim().isEmpty || _destinationController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى ملء نقطة الانطلاق والوصول للبحث عن رحلات.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }
                setState(() {
                  _showResults = true;
                });
              },
              child: const Text('البحث عن رحلات'),
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت تكملة الولايات التلقائية
  Widget _buildSuggestionsList(String fieldType) {
    if (_activeSearchField != fieldType || _filteredSuggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: Container(
        margin: const EdgeInsets.only(top: 4, bottom: 8),
        constraints: const BoxConstraints(maxHeight: 180),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(16),
          child: ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: _filteredSuggestions.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final suggestion = _filteredSuggestions[index];
              return ListTile(
                dense: true,
                leading: const Icon(Icons.location_on_outlined, color: AppTheme.secondaryColor, size: 16),
                title: Text(
                  suggestion,
                  style: const TextStyle(
                    fontSize: 13,
                  ),
                ),
                onTap: () {
                  setState(() {
                    if (fieldType == 'origin') {
                      _originController.text = suggestion;
                    } else if (fieldType == 'destination') {
                      _destinationController.text = suggestion;
                    } else if (fieldType == 'main') {
                      _mainSearchController.text = suggestion;
                      _originController.text = suggestion;
                    }

                    FocusScope.of(context).unfocus();
                    _activeSearchField = null;
                    _filteredSuggestions.clear();
                  });
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // واجهة نتائج البحث للرحلات مع التسعير الديناميكي
  Widget _buildSearchResultsView() {
    final searchResults = _getSearchResults();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // كارت معلومات التصفية والبحث
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.swap_calls, color: AppTheme.oceanMist, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${_originController.text.split('(').first} - ${_destinationController.text.split('(').first}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_formatArabicDate(_selectedDate)}  •  $_passengerCount مسافر',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryColor.withAlpha(160),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    setState(() {
                      _showResults = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: AppTheme.primaryColor,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isLoadingTrips)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.0),
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.oceanMist),
              minHeight: 2,
            ),
          ),
        const SizedBox(height: 16),

        Row(
          children: [
            const Icon(Icons.directions_bus_filled_outlined, color: AppTheme.primaryColor, size: 18),
            const SizedBox(width: 8),
            Text(
              'الرحلات المتاحة (${searchResults.length})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (searchResults.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40.0),
            child: Column(
              children: [
                const HugeIcon(icon: HugeIcons.strokeRoundedDirections01, color: Colors.grey, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'عذراً، لم نجد أي رحلات متطابقة حالياً.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'يرجى تجربة البحث عن ولاية باتنة كولاية انطلاق أو وصول.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor.withAlpha(150)),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final trip = searchResults[index];
              final hasDiscount = trip.dynamicPrice < trip.basePrice;

              return Card(
                margin: const EdgeInsets.only(bottom: 14.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.0),
                  onTap: () => _showTripDetailsBottomSheet(context, trip),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // رأسية كرت التذكرة (اسم الشركة والتقييم)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _showSogralInfoDialog(context),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        trip.companyName,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryColor,
                                          decoration: TextDecoration.underline,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.info_outline,
                                      size: 14,
                                      color: AppTheme.secondaryColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha(30),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 14),
                                const SizedBox(width: 2),
                                Text(
                                  trip.rating.toString(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // معلومات المسار والأوقات
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.departureTime,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                trip.origin.split('(').first,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondaryColor.withAlpha(160),
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  trip.duration,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textSecondaryColor.withAlpha(150),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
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
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                trip.arrivalTime,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                trip.destination.split('(').first,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondaryColor.withAlpha(160),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      if (trip.dealTag.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.oceanMist.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer_outlined, color: AppTheme.oceanMist, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                trip.dealTag,
                                style: const TextStyle(
                                  color: AppTheme.oceanMist,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14.0),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: AppTheme.alabasterGrey,
                        ),
                      ),

                      // تذييل الكارت (التسعير الديناميكي والمقاعد والحجز)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.busType,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.textSecondaryColor.withAlpha(150),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${trip.remainingSeats} مقاعد متبقية',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: trip.remainingSeats <= 4 ? Colors.red : Colors.green,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (hasDiscount)
                                    Text(
                                      '${trip.basePrice.toInt()} د.ج',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textSecondaryColor.withAlpha(150),
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  Text(
                                    '${trip.dynamicPrice.toInt()} د.ج',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              const Directionality(
                                textDirection: TextDirection.ltr,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 16,
                                  color: AppTheme.secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
            },
          ),
      ],
    );
  }



  // حوار معلومات شركة سوجرال التعريفية
  void _showSogralInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.business, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                'حول شركة سوجرال',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          content: const Text(
            'مؤسسة سوجرال (SOGRAL) هي الشركة الوطنية الجزائرية المحتكرة لتسيير واستغلال المحطات البرية لنقل المسافرين عبر كافة الولايات الجزائريّة. تأسست لتنظيم وتسيير المحطات البرية بشكل عصري وآمن، وتعتبر محطة "خروبة" بالجزائر العاصمة من أكبر وأبرز المحطات التي تسيرها الشركة وتعد القلب النابض للنقل البري في البلاد.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppTheme.textPrimaryColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'حسناً',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.oceanMist,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ورقة عرض تفاصيل الرحلة السفلية المنبثقة
  void _showTripDetailsBottomSheet(BuildContext context, MockTrip trip) {
    final hasDiscount = trip.dynamicPrice < trip.basePrice;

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
              // خط علوي للسحب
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

              // العنوان والشركة المشغلة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'تفاصيل الرحلة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _showSogralInfoDialog(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, size: 12, color: AppTheme.primaryColor),
                          SizedBox(width: 4),
                          Text(
                            'شركة سوجرال',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // تفاصيل مسار الرحلة (Origin ➔ Destination)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor.withAlpha(100),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.my_location, color: AppTheme.oceanMist, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'محطة الانطلاق',
                                style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryColor),
                              ),
                              Text(
                                trip.origin,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 9.0),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 2,
                          height: 20,
                          color: AppTheme.alabasterGrey,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.primaryColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'محطة الوصول والوصول النهائي',
                                style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryColor),
                              ),
                              Text(
                                trip.destination,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // التوقيت والخصائص
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem('وقت المغادرة', trip.departureTime, Icons.access_time),
                  _buildDetailItem('وقت الوصول المتوقع', trip.arrivalTime, Icons.access_time_filled),
                  _buildDetailItem('مدة الرحلة', trip.duration, Icons.hourglass_empty),
                ],
              ),
              const Divider(height: 32, thickness: 0.5),

              // معلومات الحافلة والشركة
              _buildRowInfoDetail('الشركة المشغلة', trip.companyName, Icons.business),
              const SizedBox(height: 10),
              _buildRowInfoDetail('نوع الرحلة والخدمات', trip.busType, Icons.directions_bus),
              const SizedBox(height: 10),
              _buildRowInfoDetail('حالة الحافلة', trip.busCondition, Icons.verified_outlined, color: AppTheme.oceanMist),
              const SizedBox(height: 10),
              
              // الخدمات والاستراحات
              Row(
                children: [
                  const Icon(Icons.room_service_outlined, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  const Text(
                    'الخدمات والاستراحات',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                  ),
                  const Spacer(),
                  // كبسولة واي فاي
                  if (trip.hasWifi) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.oceanMist.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi, size: 10, color: AppTheme.oceanMist),
                          SizedBox(width: 2),
                          Text('واي فاي', style: TextStyle(fontSize: 9, color: AppTheme.oceanMist, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  // كبسولة تلفاز
                  if (trip.hasTv) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.tv, size: 10, color: AppTheme.secondaryColor),
                          SizedBox(width: 2),
                          Text('تلفاز', style: TextStyle(fontSize: 9, color: AppTheme.secondaryColor, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  // كبسولة التوقف للراحة
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: trip.stopsForRest ? Colors.green.withAlpha(20) : Colors.red.withAlpha(20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          trip.stopsForRest ? Icons.restaurant : Icons.restaurant_menu,
                          size: 10,
                          color: trip.stopsForRest ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          trip.stopsForRest ? 'توقف للراحة' : 'رحلة مباشرة',
                          style: TextStyle(
                            fontSize: 9,
                            color: trip.stopsForRest ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              // معلومات السائق
              Row(
                children: [
                  const Icon(Icons.person_pin, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  const Text(
                    'كابتن الحافلة (السائق)',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor),
                  ),
                  const Spacer(),
                  Text(
                    trip.driverName,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor),
                  ),
                  const SizedBox(width: 8),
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
                          trip.driverRating.toString(),
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.amber),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              _buildRowInfoDetail('المقاعد الشاغرة', '${trip.remainingSeats} مقاعد متبقية', Icons.event_seat,
                  color: trip.remainingSeats <= 4 ? Colors.red : Colors.green),
              const SizedBox(height: 10),
              _buildRowInfoDetail('تقييم الرحلة', '${trip.rating} / 5.0', Icons.star, color: Colors.amber),
              const SizedBox(height: 10),
              _buildRowInfoDetail('معرف الرحلة الفريد', trip.id, Icons.vpn_key),

              const Divider(height: 32, thickness: 0.5),

              // السعر وزر تأكيد الحجز
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إجمالي التكلفة للمسافر',
                        style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryColor),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (hasDiscount) ...[
                            Text(
                              '${trip.basePrice.toInt()} د.ج',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondaryColor.withAlpha(150),
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            '${trip.dynamicPrice.toInt()} د.ج',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentScreen(
                            trip: trip,
                            tripDate: _selectedDate,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.oceanMist,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'تأكيد الحجز والدفع',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppTheme.secondaryColor),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondaryColor),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor),
        ),
      ],
    );
  }

  Widget _buildRowInfoDetail(String label, String value, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor.withAlpha(180)),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color ?? AppTheme.textPrimaryColor,
          ),
        ),
      ],
    );
  }
}
