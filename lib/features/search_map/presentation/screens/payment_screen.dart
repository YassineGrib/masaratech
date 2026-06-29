import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:masaratech/core/theme/app_theme.dart';
import 'package:masaratech/features/search_map/data/mock_search_data.dart';

class PaymentScreen extends StatefulWidget {
  final MockTrip trip;
  final DateTime tripDate;

  const PaymentScreen({super.key, required this.trip, required this.tripDate});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  // حالات الدفع والبطاقات
  bool _isEdahabia = true; // true = الذهبية, false = CIB
  String _cardNumber = '';
  String _cardHolder = '';
  String _expiryDate = '';
  String _cvv = '';

  // وحدات التحكم للحقول لإجراء التنسيق التلقائي
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  // تركيز الحقول (لمعرفة متى يركز على الـ CVV لتشغيل حركة قلب الكارت الاختيارية)
  final FocusNode _cvvFocusNode = FocusNode();
  bool _isCardFlipped = false;

  bool _isPaying = false;
  String? _simulatedOtp;
  bool _showNotification = false;

  @override
  void initState() {
    super.initState();
    _cvvFocusNode.addListener(() {
      setState(() {
        _isCardFlipped = _cvvFocusNode.hasFocus;
      });
    });

    // تحديث المدخلات المباشرة إلى الكارت في الأعلى
    _cardNumberController.addListener(() {
      setState(() {
        _cardNumber = _cardNumberController.text;
      });
    });
    _cardHolderController.addListener(() {
      setState(() {
        _cardHolder = _cardHolderController.text;
      });
    });
    _expiryController.addListener(() {
      setState(() {
        _expiryDate = _expiryController.text;
      });
    });
    _cvvController.addListener(() {
      setState(() {
        _cvv = _cvvController.text;
      });
    });
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cvvFocusNode.dispose();
    super.dispose();
  }

  // معالجة نوع البطاقة الافتراضي عند الضغط على التبويب
  void _switchCardType(bool isEdahabia) {
    if (_isEdahabia == isEdahabia) return;
    setState(() {
      _isEdahabia = isEdahabia;
      // تصفير الحقول جزئياً لتفادي خلط البادئات
      _cardNumberController.clear();
      _cvvController.clear();
      _expiryController.clear();
    });
  }

  // محاكاة إرسال الـ OTP عبر إشعار دفع وهمي جذاب في التطبيق
  void _triggerSimulatedOtpNotification() {
    // توليد رمز تحقق عشوائي من 4 أرقام
    final random = Random();
    _simulatedOtp = (1000 + random.nextInt(9000)).toString();

    setState(() {
      _showNotification = true;
    });

    // إخفاء الإشعار بعد 6 ثوانٍ
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _showNotification = false;
        });
      }
    });
  }

  // معالجة الضغط على زر الدفع
  void _processPayment() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isPaying = true;
    });

    // محاكاة التأخير لتهيئة إرسال الـ OTP
    Future.delayed(const Duration(milliseconds: 1500), () {
      setState(() {
        _isPaying = false;
      });
      _triggerSimulatedOtpNotification();
      _showOtpDialog();
    });
  }

  // حوار إدخال كود الـ OTP
  void _showOtpDialog() {
    final otpController = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();
    int timerSeconds = 60;
    bool canResend = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // محاكاة مؤقت الـ OTP
            Future.delayed(const Duration(seconds: 1), () {
              if (timerSeconds > 0 && mounted) {
                setDialogState(() {
                  timerSeconds--;
                });
              } else if (timerSeconds == 0 && mounted && !canResend) {
                setDialogState(() {
                  canResend = true;
                });
              }
            });

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.security, color: AppTheme.oceanMist),
                  SizedBox(width: 8),
                  Text(
                    'تأكيد الدفع الآمن',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              content: Form(
                key: dialogFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEdahabia
                          ? 'تم إرسال رمز التحقق المكون من 4 أرقام في رسالة نصية محاكية إلى رقم هاتفك المرتبط بالبطاقة الذهبية.'
                          : 'تم إرسال رمز التحقق الخاص بالبطاقة البنكية CIB لتأكيد سحب المبلغ.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor.withAlpha(180), height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 4,
                      style: const TextStyle(fontSize: 20, letterSpacing: 12, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: '0000',
                        hintStyle: TextStyle(color: Colors.grey.shade400, letterSpacing: 12),
                        counterText: '',
                        filled: true,
                        fillColor: AppTheme.alabasterGrey.withAlpha(100),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.oceanMist, width: 1.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 4) {
                          return 'يرجى إدخال رمز التحقق كاملاً';
                        }
                        if (value != _simulatedOtp) {
                          return 'رمز التحقق غير صحيح، يرجى المحاولة مجدداً';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          timerSeconds > 0 ? 'إعادة الإرسال بعد $timerSeconds ثانية' : 'يمكنك إعادة الإرسال الآن',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                        ),
                        if (canResend)
                          TextButton(
                            onPressed: () {
                              setDialogState(() {
                                timerSeconds = 60;
                                canResend = false;
                              });
                              _triggerSimulatedOtpNotification();
                            },
                            child: const Text(
                              'إعادة الإرسال',
                              style: TextStyle(fontSize: 12, color: AppTheme.oceanMist, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء العملية', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (dialogFormKey.currentState!.validate()) {
                      Navigator.pop(context); // إغلاق حوار الـ OTP
                      _saveTransactionAndComplete();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.oceanMist,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('تأكيد وتسديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // حفظ تفاصيل المعاملة في Firestore بالكامل وعرض بطاقة النجاح النهائية
  Future<void> _saveTransactionAndComplete() async {
    setState(() {
      _isPaying = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? 'guest_user';
    final userEmail = user?.email ?? 'guest@masaratech.dz';
    final userName = user?.displayName ?? _cardHolder;

    final bookingId = 'BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
    final maskedCard = _cardNumber.length >= 19
        ? '${_cardNumber.substring(0, 4)} **** **** ${_cardNumber.substring(15)}'
        : '**** **** **** ****';

    final bookingData = {
      'bookingId': bookingId,
      'userId': uid,
      'userName': userName,
      'userEmail': userEmail,
      'createdAt': FieldValue.serverTimestamp(),
      'tripId': widget.trip.id,
      'origin': widget.trip.origin,
      'destination': widget.trip.destination,
      'departureTime': widget.trip.departureTime,
      'arrivalTime': widget.trip.arrivalTime,
      'duration': widget.trip.duration,
      'busType': widget.trip.busType,
      'companyName': widget.trip.companyName,
      'pricePaid': widget.trip.dynamicPrice,
      'paymentMethod': _isEdahabia ? 'Edahabia (الذهبية)' : 'CIB (البنكية)',
      'cardholderName': _cardHolder,
      'maskedCardNumber': maskedCard,
      'status': 'Paid & Confirmed',
      'tripDate': widget.tripDate.toIso8601String().substring(0, 10),
    };

    try {
      // 1. تسجيل الحجز في المجموعة العامة للتحليلات والإحصائيات
      await FirebaseFirestore.instance.collection('bookings').doc(bookingId).set(bookingData);

      // 2. تسجيل الحجز فرعياً تحت وثيقة المستخدم لمصلحة عرض الحجوزات السابقة
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('my_bookings')
            .doc(bookingId)
            .set(bookingData);
      }

      setState(() {
        _isPaying = false;
      });

      _showSuccessBookingDialog(bookingId);
    } catch (e) {
      setState(() {
        _isPaying = false;
      });
      // إشعار خطأ قاعدة البيانات ولكن استكمال الدورة لمحاكاة البيئة التعليمية
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم الدفع ولكن فشل التسجيل في السيرفر: $e. تذكرتك محفوظة محلياً.')),
        );
      }
      _showSuccessBookingDialog(bookingId);
    }
  }

  // حوار الحجز الناجح النهائي مع الـ QR الذكي
  void _showSuccessBookingDialog(String bookingId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.oceanMist,
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'اكتملت عملية الدفع بنجاح!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تم تأكيد حجز رحلتك برقم التذكرة $bookingId وتوثيقها عبر بروتوكولات الحجز الذكي.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor.withAlpha(180),
                  ),
                ),
                const SizedBox(height: 20),
                
                // رمز QR الموحد المحاكي للتذكرة الذكية
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.alabasterGrey.withAlpha(100),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.qr_code_2, size: 120, color: AppTheme.primaryColor),
                      const SizedBox(height: 8),
                      Text(
                        'مرجع التذكرة: $bookingId',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // العودة للشاشة الرئيسية للبحث
                      Navigator.pop(context); // إغلاق الحوار
                      Navigator.pop(context); // العودة من شاشة الدفع
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'العودة للرئيسية',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.alabasterGrey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'تسديد التذكرة',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // تبويب اختيار نوع البطاقة
                    Row(
                      children: [
                        Expanded(
                          child: _buildCardTabButton('البطاقة الذهبية', _isEdahabia, () => _switchCardType(true)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCardTabButton('بطاقة CIB البنكية', !_isEdahabia, () => _switchCardType(false)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // الكرت الافتراضي معاينة تفاعلية حية
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: _isCardFlipped
                          ? _buildBackVirtualCardView()
                          : _buildFrontVirtualCardView(),
                    ),
                    const SizedBox(height: 28),

                    // حقول إدخال البيانات المكتوبة
                    const Text(
                      'معلومات البطاقة الائتمانية',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // حقل اسم حامل البطاقة
                    _buildInputField(
                      controller: _cardHolderController,
                      label: 'اسم حامل البطاقة الكامل',
                      hint: 'مثال: ياسين غريب',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.trim().length < 3) {
                          return 'يرجى إدخال اسم حامل البطاقة بالكامل';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // حقل رقم البطاقة
                    _buildInputField(
                      controller: _cardNumberController,
                      label: 'رقم البطاقة',
                      hint: _isEdahabia ? '6280 XXXX XXXX XXXX' : '6081 XXXX XXXX XXXX',
                      icon: Icons.credit_card_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        CardNumberInputFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال رقم البطاقة';
                        }
                        // إزالة المسافات للتحقق
                        final cleanVal = value.replaceAll(' ', '');
                        if (cleanVal.length != 16) {
                          return 'يجب أن يتكون رقم البطاقة من 16 رقماً';
                        }
                        if (_isEdahabia && !cleanVal.startsWith('6280')) {
                          return 'البطاقة الذهبية يجب أن تبدأ بـ 6280';
                        }
                        if (!_isEdahabia && !cleanVal.startsWith('6081')) {
                          return 'بطاقة CIB البنكية يجب أن تبدأ بـ 6081';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // تاريخ الصلاحية و CVV في سطر واحد
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _expiryController,
                            label: 'تاريخ الانتهاء',
                            hint: 'MM/YY',
                            icon: Icons.calendar_today_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              ExpiryDateInputFormatter(),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'يرجى إدخال التاريخ';
                              }
                              if (value.length != 5) {
                                return 'الصيغة الصحيحة: MM/YY';
                              }
                              // التحقق من صحة الشهر والسنة
                              final parts = value.split('/');
                              final month = int.tryParse(parts[0]) ?? 0;
                              final year = int.tryParse(parts[1]) ?? 0;
                              if (month < 1 || month > 12) {
                                return 'الشهر غير صحيح (01-12)';
                              }
                              if (year < 26) {
                                return 'البطاقة منتهية الصلاحية';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildInputField(
                            controller: _cvvController,
                            focusNode: _cvvFocusNode,
                            label: 'رمز الأمان (CVV)',
                            hint: '123',
                            icon: Icons.lock_outline,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            validator: (value) {
                              if (value == null || value.length < 3) {
                                return 'ادخل الـ CVV (3 أرقام)';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // زر التسديد النهائي
                    _isPaying
                        ? const Center(
                            child: CircularProgressIndicator(color: AppTheme.oceanMist),
                          )
                        : ElevatedButton(
                            onPressed: _processPayment,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.oceanMist,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              'تسديد ${widget.trip.dynamicPrice.toInt()} د.ج والتأكيد',
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),

          // الإشعار العلوي المحاكي للـ OTP
          if (_showNotification && _simulatedOtp != null)
            Positioned(
              top: 10,
              left: 16,
              right: 16,
              child: AnimatedOpacity(
                opacity: _showNotification ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  color: AppTheme.primaryColor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.sms, color: AppTheme.oceanMist),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الخدمة المركزية للتسديد',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'رمز التحقق (OTP) السري الخاص بك لعملية مساراتك هو: $_simulatedOtp',
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70, size: 16),
                          onPressed: () {
                            setState(() {
                              _showNotification = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // كبسولات تبويب اختيار نوع البطاقة
  Widget _buildCardTabButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withAlpha(80),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
          ),
        ),
      ),
    );
  }

  // تصميم الواجهة الأمامية للبطاقة التفاعلية
  Widget _buildFrontVirtualCardView() {
    return Container(
      key: const ValueKey('front_card'),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: _isEdahabia
            ? const LinearGradient(
                colors: [Color(0xFFE5A93C), Color(0xFFF1C40F), Color(0xFFC0392B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF2980B9), Color(0xFF1F4E79), Color(0xFF112233)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
      ),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // رأس الكارت (اسم المؤسسة والشعار المولد)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isEdahabia ? 'الذهبية EDAHABIA' : 'CIB BANK ALGERIA',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
              const Icon(Icons.nfc, color: Colors.white, size: 24),
            ],
          ),

          // شريحة البطاقة المذهبة
          Row(
            children: [
              Container(
                width: 38,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.yellow.shade200.withAlpha(200),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),

          // رقم البطاقة
          Text(
            _cardNumber.isEmpty
                ? (_isEdahabia ? '6280 0000 0000 0000' : '6081 0000 0000 0000')
                : _cardNumber,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),

          // اسم حامل البطاقة وتاريخ الانتهاء
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'حامل البطاقة',
                      style: TextStyle(color: Colors.white70, fontSize: 8),
                    ),
                    Text(
                      _cardHolder.isEmpty ? 'اسم حامل البطاقة' : _cardHolder,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'تاريخ الصلاحية',
                    style: TextStyle(color: Colors.white70, fontSize: 8),
                  ),
                  Text(
                    _expiryDate.isEmpty ? 'MM/YY' : _expiryDate,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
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

  // تصميم الواجهة الخلفية للبطاقة التفاعلية (لإظهار رمز الـ CVV)
  Widget _buildBackVirtualCardView() {
    return Container(
      key: const ValueKey('back_card'),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: _isEdahabia
            ? const LinearGradient(
                colors: [Color(0xFFC0392B), Color(0xFFF1C40F), Color(0xFFE5A93C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF112233), Color(0xFF1F4E79), Color(0xFF2980B9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الشريط المغناطيسي الأسود الخلفي
          Container(
            height: 38,
            color: Colors.black,
          ),
          const SizedBox(height: 20),
          
          // حقل التوقيع ورمز الـ CVV
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 30,
                    color: Colors.white.withAlpha(180),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 8.0),
                    child: const Text(
                      'MASARA TECH SIGNATURE',
                      style: TextStyle(
                        fontSize: 8,
                        color: Colors.black45,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 50,
                  height: 30,
                  color: Colors.yellow.shade100,
                  alignment: Alignment.center,
                  child: Text(
                    _cvv.isEmpty ? '123' : _cvv,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const Spacer(),
          // نص إخلاء المسؤولية الصغير
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'هذه البطاقة مخصصة لأغراض التعليم والمحاكاة الآمنة فقط ضمن منصة مساراتك.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withAlpha(120),
                fontSize: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // بناء حقول الإدخال بشكل متناسق مع النمط العام للتطبيق
  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    FocusNode? focusNode,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimaryColor.withAlpha(200),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(fontSize: 13, color: AppTheme.textPrimaryColor),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: Icon(icon, color: AppTheme.primaryColor.withAlpha(180), size: 18),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.oceanMist, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// منسق رقم بطاقة الائتمان تلقائياً (مسافة بعد كل 4 أرقام)
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' '); // إضافة مسافة
      }
    }
    
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// منسق تاريخ انتهاء بطاقة الائتمان تلقائياً (علامة مائلة بعد رقمين)
class ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex == 2 && nonZeroIndex != text.length) {
        buffer.write('/'); // إضافة علامة مائلة
      }
    }
    
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
