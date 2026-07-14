import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // استيراد فايرستور مباشرة
import '../../../../core/theme/app_theme.dart';
import '../../../../core/routing/app_router.dart';
import 'financial_details_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // حالات الإعدادات
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'العربية';

  // بيانات المستخدم الشخصية المزامنة مع Firebase Cloud Firestore
  String _phone = '+213 555 123 456';
  String _municipality = 'المرادية، الجزائر العاصمة';
  String _nin = '109876543210987654';
  String _birthDate = '15 ديسمبر 1995';
  String _bloodType = 'O+ (موجب)';
  String _gender = 'ذكر';
  bool _isLoadingData = true;

  // إحصائيات المشتريات والرحلات ديناميكياً من Firestore
  double _totalSpent = 4500.0;
  int _completedTripsCount = 14;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // تحميل البيانات الشخصية من Cloud Firestore مباشرة
  Future<void> _loadProfileData() async {
    setState(() {
      _isLoadingData = true;
    });
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          setState(() {
            _phone = data['phone'] ?? '+213 555 123 456';
            _municipality = data['municipality'] ?? 'المرادية، الجزائر العاصمة';
            _nin = data['nin'] ?? '109876543210987654';
            _birthDate = data['birthDate'] ?? '15 ديسمبر 1995';
            _bloodType = data['bloodType'] ?? 'O+ (موجب)';
            _gender = data['gender'] ?? 'ذكر';
          });
        } else {
          // في حال عدم وجود وثيقة في Firestore بعد (مثلاً حساب قديم) نقوم بإنشائها بالقيم الافتراضية
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? 'ياسين غريب',
            'email': user.email ?? 'yacine.grib@masaratech.dz',
            'phone': _phone,
            'municipality': _municipality,
            'nin': _nin,
            'birthDate': _birthDate,
            'bloodType': _bloodType,
            'gender': _gender,
          });
        }

        // جلب الحجوزات لحساب إجمالي المشتريات والرحلات المكتملة ديناميكياً
        final bookingsSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('my_bookings')
            .get();

        if (bookingsSnapshot.docs.isNotEmpty) {
          double spentSum = 0;
          int completedCount = 0;
          final todayStr = DateTime.now().toIso8601String().substring(0, 10);

          for (var doc in bookingsSnapshot.docs) {
            final data = doc.data();
            spentSum += (data['pricePaid'] as num?)?.toDouble() ?? 0.0;
            final tripDate = data['tripDate']?.toString() ?? todayStr;
            if (tripDate.compareTo(todayStr) < 0) {
              completedCount++;
            }
          }

          setState(() {
            _totalSpent = spentSum;
            _completedTripsCount = completedCount;
          });
        } else {
          // إذا لم تكن هناك أي حجوزات بعد، نضع صفر كقيم افتراضية للمستخدم الجديد
          setState(() {
            _totalSpent = 0.0;
            _completedTripsCount = 0;
          });
        }

        setState(() {
          _isLoadingData = false;
        });
      } catch (e) {
        setState(() {
          _isLoadingData = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ أثناء تحميل البيانات من Firestore: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } else {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  // حفظ ومزامنة البيانات وتحديث الوثيقة مباشرة في Cloud Firestore
  Future<void> _saveProfileData({
    required String name,
    required String phone,
    required String municipality,
    required String nin,
    required String birthDate,
    required String bloodType,
    required String gender,
  }) async {
    setState(() {
      _isLoadingData = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // 1. تحديث الاسم في Firebase Auth
        await user.updateDisplayName(name);
        
        // 2. تحديث الحقول مباشرة في Cloud Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': user.email ?? 'yacine.grib@masaratech.dz',
          'phone': phone,
          'municipality': municipality,
          'nin': nin,
          'birthDate': birthDate,
          'bloodType': bloodType,
          'gender': gender,
        }, SetOptions(merge: true));
        
        // 3. إعادة تحميل البيانات وتحديث الواجهة
        await _loadProfileData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حفظ وتحديث البيانات في فايربيز بنجاح!'),
              backgroundColor: AppTheme.oceanMist,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ في فايربيز: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoadingData) ...[
                const LinearProgressIndicator(
                  color: AppTheme.oceanMist,
                  backgroundColor: AppTheme.alabasterGrey,
                ),
                const SizedBox(height: 8),
              ],
              // 1. عنوان الصفحة الرئيسي العلوي
              const SizedBox(height: 8),
              Text(
                'حسابي الشخصي',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 12), // تقليل المسافة لأن كرت البروفايل له إزاحة للأعلى

              // 2. بطاقة الأفاتار الطافية والاسم باللغة العربية فقط
              _buildAvatarCard(),
              
              const SizedBox(height: 20),

              // 3. قسم الملخص المالي والرحلات (Financial Summary & Trips Section)
              _buildSectionHeader(HugeIcons.strokeRoundedWallet01, 'الملخص المالي والرحلات'),
              const SizedBox(height: 8),
              _buildWalletAndTripsCard(),

              const SizedBox(height: 20),

              // 4. قسم المعلومات الشخصية (Personal Info Section) مع زر تعديل تفاعلي
              _buildSectionHeader(
                HugeIcons.strokeRoundedUser02, 
                'المعلومات الشخصية',
                trailing: TextButton.icon(
                  onPressed: () => _showEditProfileBottomSheet(context),
                  icon: const Icon(Icons.edit_outlined, size: 16, color: AppTheme.secondaryColor),
                  label: const Text(
                    'تعديل',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildPersonalInfoCard(),

              const SizedBox(height: 20),

              // 5. قسم الإعدادات العامة (Settings Section)
              _buildSectionHeader(HugeIcons.strokeRoundedSettings01, 'الإعدادات العامة'),
              const SizedBox(height: 8),
              _buildSettingsCard(),

              const SizedBox(height: 32),

              // 6. تذييل الصفحة: اسم التطبيق والإصدار في الأسفل تماماً (App Version Footer)
              _buildAppVersionFooter(),
              const SizedBox(height: 80), // مسافة فارغة لتجنب تغطية شريط التنقل السفلي العائم
            ],
          ),
        ),
      ),
    );
  }

  // بطاقة الأفاتار الطافية فوق حدود الكرت العلوية (Offset Avatar Card) مع خلفية زخرفية (Pattern)
  Widget _buildAvatarCard() {
    const double avatarRadius = 48.0;

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        // 1. البطاقة الخلفية التي تطفو تحت الأفاتار
        Container(
          margin: const EdgeInsets.only(top: 24.0), // جعل الأفاتار يدخل أكثر في الكارت (إزاحة أصغر)
          width: double.infinity,
          child: Card(
            clipBehavior: Clip.antiAlias, // لقص خلفية التدرج والزخرفة مع حواف الكارت الدائرية
            child: Column(
              children: [
                // رأسية الكارت المزخرفة بتدرج وموجات ناعمة (Pattern Header) - ارتفاع أقل لتقليل الفراغ
                CustomPaint(
                  size: const Size(double.infinity, 64),
                  painter: AvatarHeaderPatternPainter(),
                ),
                
                // المساحة البيضاء المخصصة للاسم والتفاصيل (تقليص الحواف لتقليل الارتفاع الإجمالي)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 16.0),
                  child: Column(
                    children: [
                      // الاسم باللغة العربية فقط كطلب المستخدم
                      Text(
                        FirebaseAuth.instance.currentUser?.displayName ?? 'ياسين غريب',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        FirebaseAuth.instance.currentUser?.email ?? 'yacine.grib@masaratech.dz',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryColor.withAlpha(180),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. الأفاتار الدائري الطافي في الأعلى ومنتصف البطاقة تماماً
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.all(4.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: avatarRadius,
              backgroundColor: AppTheme.backgroundColor,
              backgroundImage: AssetImage(_gender == 'أنثى' ? 'assets/avatars/avatar_female.png' : 'assets/avatars/avatar_male.png'),
            ),
          ),
        ),
      ],
    );
  }

  // عنوان القسم مع أيقونة مع جزء اختياري إضافي (تعديل)
  Widget _buildSectionHeader(List<List<dynamic>> icon, String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        children: [
          HugeIcon(
            icon: icon,
            color: AppTheme.primaryColor,
            size: 20.0,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          if (trailing != null) ...[
            const Spacer(),
            trailing,
          ],
        ],
      ),
    );
  }

  // بطاقة معلومات المستخدم الشخصية ديناميكياً
  Widget _buildPersonalInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow('الاسم الكامل', FirebaseAuth.instance.currentUser?.displayName ?? 'ياسين غريب', HugeIcons.strokeRoundedUser02),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('رقم الهاتف', _phone, HugeIcons.strokeRoundedCall02),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('البلدية / الولاية', _municipality, HugeIcons.strokeRoundedLocation01),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('رقم التعريف الوطني (NIN)', _nin, HugeIcons.strokeRoundedIdentityCard),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('تاريخ الميلاد', _birthDate, HugeIcons.strokeRoundedCalendar02),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('فصيلة الدم', _bloodType, HugeIcons.strokeRoundedFavourite),
            const Divider(height: 24, thickness: 0.5),
            _buildInfoRow('الجنس', _gender, HugeIcons.strokeRoundedUser02),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, List<List<dynamic>> icon) {
    return Row(
      children: [
        HugeIcon(icon: icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textSecondaryColor.withAlpha(180),
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // بطاقة الملخص المالي والرحلات المنجزة تفاعلياً
  Widget _buildWalletAndTripsCard() {
    // تنسيق وعرض الرقم المالي بفواصل الآلاف المناسبة
    final totalSpentFormatted = _totalSpent.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          children: [
            // قسم الملخص المالي تفاعلي
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FinancialDetailsScreen()),
                  );
                },
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    children: [
                      Text(
                        'إجمالي المشتريات',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor.withAlpha(200)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$totalSpentFormatted د.ج',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.oceanMist,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 11,
                            color: AppTheme.oceanMist.withAlpha(200),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: 1,
              height: 44,
              color: AppTheme.backgroundColor,
            ),
            // الرحلات المكتملة
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  children: [
                    Text(
                      'الرحلات المكتملة',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor.withAlpha(200)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$_completedTripsCount رحلة',
                      style: const TextStyle(
                        fontSize: 16,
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
      ),
    );
  }

  // ورقة تعديل البيانات الشخصية بستايل Soft UI الجذاب والمنسق
  void _showEditProfileBottomSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: FirebaseAuth.instance.currentUser?.displayName ?? 'ياسين غريب');
    final phoneController = TextEditingController(text: _phone);
    final municipalityController = TextEditingController(text: _municipality);
    final ninController = TextEditingController(text: _nin);
    final birthDateController = TextEditingController(text: _birthDate);
    final bloodTypeController = TextEditingController(text: _bloodType);
    final genderController = TextEditingController(text: _gender);

    // الخيارات المعرفة مسبقاً لفصيلة الدم والجنس
    final List<String> bloodTypesList = [
      'O+ (موجب)', 'O- (سالب)',
      'A+ (موجب)', 'A- (سالب)',
      'B+ (موجب)', 'B- (سالب)',
      'AB+ (موجب)', 'AB- (سالب)',
    ];

    final List<String> gendersList = [
      'ذكر',
      'أنثى',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // جعل خلفية لوحة التعديل بيضاء تماماً للتمييز والوضوح
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedUser02,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'تعديل البيانات الشخصية',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // الاسم الكامل
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      hintText: 'الاسم الكامل',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedUser02, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'الرجاء إدخال الاسم الكامل' : null,
                  ),
                  const SizedBox(height: 12),

                  // رقم الهاتف
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'رقم الهاتف',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedCall02, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'الرجاء إدخال رقم الهاتف' : null,
                  ),
                  const SizedBox(height: 12),

                  // البلدية / الولاية
                  TextFormField(
                    controller: municipalityController,
                    decoration: const InputDecoration(
                      hintText: 'البلدية / الولاية',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'الرجاء تحديد البلدية والولاية' : null,
                  ),
                  const SizedBox(height: 12),

                  // رقم التعريف الوطني (NIN)
                  TextFormField(
                    controller: ninController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'رقم التعريف الوطني (NIN)',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedIdentityCard, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'الرجاء إدخال رقم NIN' : null,
                  ),
                  const SizedBox(height: 12),

                  // تاريخ الميلاد (DatePicker تفاعلي)
                  TextFormField(
                    controller: birthDateController,
                    readOnly: true, // حظر الإدخال اليدوي لتجنب الأخطاء
                    decoration: const InputDecoration(
                      hintText: 'تاريخ الميلاد',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedCalendar02, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime(1995, 12, 15),
                        firstDate: DateTime(1930),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: AppTheme.primaryColor,
                                onPrimary: Colors.white,
                                onSurface: AppTheme.textPrimaryColor,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (pickedDate != null) {
                        final monthsArabic = [
                          'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
                          'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
                        ];
                        String formattedDate = "${pickedDate.day} ${monthsArabic[pickedDate.month - 1]} ${pickedDate.year}";
                        birthDateController.text = formattedDate;
                      }
                    },
                    validator: (val) => val == null || val.trim().isEmpty ? 'الرجاء تحديد تاريخ الميلاد' : null,
                  ),
                  const SizedBox(height: 12),

                  // فصيلة الدم (قائمة خيارات منسدلة مغلقة للتحكم الكامل بالـ UX)
                  DropdownButtonFormField<String>(
                    initialValue: bloodTypesList.contains(bloodTypeController.text) ? bloodTypeController.text : null,
                    decoration: const InputDecoration(
                      hintText: 'فصيلة الدم',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedFavourite, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    items: bloodTypesList.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        bloodTypeController.text = val;
                      }
                    },
                    validator: (val) => val == null || val.isEmpty ? 'الرجاء تحديد فصيلة الدم' : null,
                  ),
                  const SizedBox(height: 12),

                  // الجنس (قائمة خيارات منسدلة للتحكم الكامل بالـ UX)
                  DropdownButtonFormField<String>(
                    initialValue: gendersList.contains(genderController.text) ? genderController.text : null,
                    decoration: const InputDecoration(
                      hintText: 'الجنس',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: HugeIcon(icon: HugeIcons.strokeRoundedUser02, color: AppTheme.primaryColor, size: 20),
                      ),
                    ),
                    items: gendersList.map((g) {
                      return DropdownMenuItem<String>(
                        value: g,
                        child: Text(g),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        genderController.text = val;
                      }
                    },
                    validator: (val) => val == null || val.isEmpty ? 'الرجاء تحديد الجنس' : null,
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(context);
                        await _saveProfileData(
                          name: nameController.text.trim(),
                          phone: phoneController.text.trim(),
                          municipality: municipalityController.text.trim(),
                          nin: ninController.text.trim(),
                          birthDate: birthDateController.text.trim(),
                          bloodType: bloodTypeController.text.trim(),
                          gender: genderController.text.trim(),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'حفظ التغييرات',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // بطاقة الإعدادات العامة (Switchers & Language)
  Widget _buildSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // خيار تفعيل التنبيهات
            _buildSwitchTile(
              HugeIcons.strokeRoundedNotification01,
              'تنبيهات التطبيق',
              _notificationsEnabled,
              (val) {
                setState(() {
                  _notificationsEnabled = val;
                });
              },
            ),
            const Divider(height: 24, thickness: 0.5),
            
            // خيار تفعيل المظهر الداكن
            _buildSwitchTile(
              HugeIcons.strokeRoundedMoon,
              'المظهر الداكن (Dark Mode)',
              _darkModeEnabled,
              (val) {
                setState(() {
                  _darkModeEnabled = val;
                });
              },
            ),
            const Divider(height: 24, thickness: 0.5),
            
            // خيار تبديل اللغة
            Row(
              children: [
                const HugeIcon(
                  icon: HugeIcons.strokeRoundedGlobal,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text(
                  'لغة التطبيق',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                const Spacer(),
                DropdownButton<String>(
                  value: _selectedLanguage,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
                  items: <String>['العربية', 'Français', 'English']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedLanguage = newValue;
                      });
                    }
                  },
                ),
              ],
            ),
            const Divider(height: 24, thickness: 0.5),

            InkWell(
              onTap: () {
                // العودة لشاشة تسجيل الدخول
                Navigator.pushNamedAndRemoveUntil(context, AppRouter.auth, (route) => false);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedLogout01,
                      color: Colors.red,
                      size: 20.0,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(List<List<dynamic>> icon, String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        HugeIcon(icon: icon, color: AppTheme.primaryColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryColor,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppTheme.oceanMist,
          activeTrackColor: AppTheme.oceanMist.withAlpha(100),
        ),
      ],
    );
  }

  // تذييل الصفحة الذي يحتوي على اسم التطبيق والنسخة
  Widget _buildAppVersionFooter() {
    return Column(
      children: [
        Text(
          'مساراتك - منصة النقل البري الجزائري الموحدة',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondaryColor.withAlpha(150),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'النسخة 1.0.0 (Build 12)',
          style: TextStyle(
            fontSize: 10,
            color: AppTheme.textSecondaryColor.withAlpha(120),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// رسم خلفية تدرجية ومسارات متموجة ناعمة لكرت البروفايل (Tech Wave Pattern)
class AvatarHeaderPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. تدرج الخلفية الأساسي (من Yale Blue إلى Baltic Blue)
    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      colors: [
        AppTheme.primaryColor,
        AppTheme.secondaryColor.withAlpha(220),
      ],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    // 2. رسم خطوط نمطية زخرفية (Abstract Circles)
    final patternPaint = Paint()
      ..color = Colors.white.withAlpha(20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // دوائر متداخلة ناعمة
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.2), 60, patternPaint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.8), 85, patternPaint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.8), 45, patternPaint);

    // 3. رسم مسارات متموجة تعبر عن اسم التطبيق "مساراتك" (Smooth Waves)
    final pathPaint = Paint()
      ..color = AppTheme.oceanMist.withAlpha(35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final path1 = Path()
      ..moveTo(0, size.height * 0.6)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.2, size.width * 0.65, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.95, size.width, size.height * 0.5);

    canvas.drawPath(path1, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
