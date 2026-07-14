import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/dashboard_theme.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _commissionController = TextEditingController(text: '10');
  final _paymentProcessingFeeController = TextEditingController(text: '1.5');
  final _vatController = TextEditingController(text: '0');
  final _minBookingPriceController = TextEditingController(text: '200');
  final _maxSeatsPerUserController = TextEditingController(text: '4');
  final _appVersionController = TextEditingController(text: '1.0.0');
  final _supportPhoneController = TextEditingController(text: '0555123456');
  final _supportEmailController = TextEditingController(text: 'support@masaratech.dz');

  bool _maintenanceMode = false;
  bool _dynamicPricing = true;
  bool _allowGuestBooking = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _commissionController.dispose();
    _paymentProcessingFeeController.dispose();
    _vatController.dispose();
    _minBookingPriceController.dispose();
    _maxSeatsPerUserController.dispose();
    _appVersionController.dispose();
    _supportPhoneController.dispose();
    _supportEmailController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('settings').doc('app_config').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _commissionController.text = ((data['commissionRate'] as num?)?.toDouble() ?? 10.0).toStringAsFixed(1);
        _paymentProcessingFeeController.text = ((data['paymentProcessingFee'] as num?)?.toDouble() ?? 1.5).toStringAsFixed(1);
        _vatController.text = ((data['vat'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(1);
        _minBookingPriceController.text = ((data['minBookingPrice'] as num?)?.toDouble() ?? 200.0).toStringAsFixed(0);
        _maxSeatsPerUserController.text = ((data['maxSeatsPerUser'] as num?)?.toInt() ?? 4).toString();
        _appVersionController.text = data['appVersion']?.toString() ?? '1.0.0';
        _supportPhoneController.text = data['supportPhone']?.toString() ?? '0555123456';
        _supportEmailController.text = data['supportEmail']?.toString() ?? 'support@masaratech.dz';

        _maintenanceMode = data['maintenanceMode'] as bool? ?? false;
        _dynamicPricing = data['dynamicPricing'] as bool? ?? true;
        _allowGuestBooking = data['allowGuestBooking'] as bool? ?? false;
      } else {
        // إنشاء القيم الافتراضية
        await FirebaseFirestore.instance.collection('settings').doc('app_config').set({
          'commissionRate': 10.0,
          'paymentProcessingFee': 1.5,
          'vat': 0.0,
          'minBookingPrice': 200.0,
          'maxSeatsPerUser': 4,
          'appVersion': '1.0.0',
          'supportPhone': '0555123456',
          'supportEmail': 'support@masaratech.dz',
          'maintenanceMode': false,
          'dynamicPricing': true,
          'allowGuestBooking': false,
        });
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveSettings() async {
    final rate = double.tryParse(_commissionController.text.trim());
    final processingFee = double.tryParse(_paymentProcessingFeeController.text.trim());
    final vat = double.tryParse(_vatController.text.trim());
    final minPrice = double.tryParse(_minBookingPriceController.text.trim());
    final maxSeats = int.tryParse(_maxSeatsPerUserController.text.trim());
    final appVersion = _appVersionController.text.trim();
    final supportPhone = _supportPhoneController.text.trim();
    final supportEmail = _supportEmailController.text.trim();

    if (rate == null || rate < 0 || rate > 100 ||
        processingFee == null || processingFee < 0 || processingFee > 100 ||
        vat == null || vat < 0 || vat > 100 ||
        minPrice == null || minPrice < 0 ||
        maxSeats == null || maxSeats <= 0 ||
        appVersion.isEmpty || supportPhone.isEmpty || supportEmail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء التحقق من صحة كافة الحقول والمدخلات!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('settings').doc('app_config').set({
        'commissionRate': rate,
        'paymentProcessingFee': processingFee,
        'vat': vat,
        'minBookingPrice': minPrice,
        'maxSeatsPerUser': maxSeats,
        'appVersion': appVersion,
        'supportPhone': supportPhone,
        'supportEmail': supportEmail,
        'maintenanceMode': _maintenanceMode,
        'dynamicPricing': _dynamicPricing,
        'allowGuestBooking': _allowGuestBooking,
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ وتطبيق كافة إعدادات النظام بنجاح!'),
          backgroundColor: DashboardTheme.oceanMist,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء الحفظ: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardTheme.alabasterGrey,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DashboardTheme.yaleBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // رأس الصفحة
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إعدادات النظام والعمولة المالية',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: DashboardTheme.yaleBlue,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'إدارة المعاملات، الضرائب، نسب الاستقطاع المالي للرحلات، وحالة تشغيل التطبيق.',
                            style: TextStyle(fontSize: 12, color: DashboardTheme.textSecondaryColor),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _saveSettings,
                        icon: const Icon(Icons.save_rounded, color: Colors.white, size: 16),
                        label: const Text(
                          'حفظ وتطبيق الإعدادات',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DashboardTheme.oceanMist,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // شبكة الإعدادات الثنائية
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 600,
                      mainAxisExtent: 380,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    children: [
                      // القسم 1: إعدادات العمولة والرسوم
                      _buildSettingsCard(
                        title: 'العمولات والرسوم المالية',
                        icon: Icons.monetization_on_rounded,
                        children: [
                          _buildInputField(
                            controller: _commissionController,
                            label: 'نسبة عمولة منصة مساراتك',
                            hint: 'النسبة المقتطعة من إجمالي سعر التذكرة',
                            suffix: '%',
                          ),
                          const Divider(height: 24),
                          _buildInputField(
                            controller: _paymentProcessingFeeController,
                            label: 'رسوم معالجة الدفع الإلكتروني',
                            hint: 'رسوم المعاملة (الذهبية أو البطاقة البنكية)',
                            suffix: '%',
                          ),
                          const Divider(height: 24),
                          _buildInputField(
                            controller: _vatController,
                            label: 'ضريبة القيمة المضافة (VAT)',
                            hint: 'نسبة الضريبة الإضافية على التذكرة',
                            suffix: '%',
                          ),
                        ],
                      ),

                      // القسم 2: إعدادات تشغيل المنصة وحالة التطبيق
                      _buildSettingsCard(
                        title: 'حالة تشغيل المنصة والأمان',
                        icon: Icons.admin_panel_settings_rounded,
                        children: [
                          _buildSwitchField(
                            value: _maintenanceMode,
                            label: 'وضع صيانة التطبيق والمنصة',
                            hint: 'يقوم بتعطيل عمليات الحجز والبحث مؤقتاً في التطبيق للركاب',
                            onChanged: (val) => setState(() => _maintenanceMode = val),
                          ),
                          const Divider(height: 24),
                          _buildSwitchField(
                            value: _dynamicPricing,
                            label: 'التسعير الديناميكي الذكي للرحلات',
                            hint: 'يسمح بتغيير طفيف للأسعار بناءً على الطلب وحجم المقاعد الشاغرة',
                            onChanged: (val) => setState(() => _dynamicPricing = val),
                          ),
                          const Divider(height: 24),
                          _buildSwitchField(
                            value: _allowGuestBooking,
                            label: 'السماح بالحجز للزوار بدون حساب',
                            hint: 'تمكين الركاب من حجز تذكرة دون تسجيل حساب كامل لتسهيل الشراء',
                            onChanged: (val) => setState(() => _allowGuestBooking = val),
                          ),
                        ],
                      ),

                      // القسم 3: إعدادات الحجوزات والنسخ
                      _buildSettingsCard(
                        title: 'حدود الحجز وإصدارات التطبيق',
                        icon: Icons.app_settings_alt_rounded,
                        children: [
                          _buildInputField(
                            controller: _minBookingPriceController,
                            label: 'الحد الأدنى لسعر التذكرة المتاح',
                            hint: 'أقل تسعيرة ممكنة لأي رحلة داخل النظام',
                            suffix: 'د.ج',
                          ),
                          const Divider(height: 24),
                          _buildInputField(
                            controller: _maxSeatsPerUserController,
                            label: 'أقصى عدد تذاكر في الحجز الواحد',
                            hint: 'الحد الأقصى للمقاعد التي يمكن لراكب واحد حجزها دفعة واحدة',
                            suffix: 'تذاكر',
                          ),
                          const Divider(height: 24),
                          _buildInputField(
                            controller: _appVersionController,
                            label: 'رقم الإصدار النشط للتطبيق الأساسي',
                            hint: 'تحديد إصدار التطبيق (رقم النسخة للتحقق من التحديثات)',
                            suffix: 'إصدار',
                          ),
                        ],
                      ),

                      // القسم 4: معلومات الدعم الفني والاتصال
                      _buildSettingsCard(
                        title: 'الدعم الفني وبيانات الاتصال للركاب',
                        icon: Icons.contact_phone_rounded,
                        children: [
                          _buildInputField(
                            controller: _supportPhoneController,
                            label: 'رقم هاتف خدمة العملاء والدعم',
                            hint: 'الرقم الساخن للاتصال بخدمة الدعم الفني',
                            suffix: 'هاتف',
                          ),
                          const Divider(height: 24),
                          _buildInputField(
                            controller: _supportEmailController,
                            label: 'البريد الإلكتروني المعتمد للمساعدة',
                            hint: 'البريد المخصص لاستقبال الشكاوى وحل مشكلات التذاكر',
                            suffix: 'بريد',
                          ),
                          const SizedBox(height: 20),
                          const Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: DashboardTheme.oceanMist, size: 16),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'تظهر هذه البيانات مباشرة في شاشة معلومات التطبيق وقسم المساعدة لدى الركاب.',
                                  style: TextStyle(fontSize: 10, color: DashboardTheme.textSecondaryColor),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: DashboardTheme.yaleBlue, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: DashboardTheme.yaleBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
  }) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: DashboardTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hint,
                style: const TextStyle(fontSize: 10, color: DashboardTheme.textSecondaryColor),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              suffixText: suffix,
              suffixStyle: const TextStyle(fontSize: 11, color: DashboardTheme.textSecondaryColor),
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchField({
    required bool value,
    required String label,
    required String hint,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: DashboardTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hint,
                style: const TextStyle(fontSize: 10, color: DashboardTheme.textSecondaryColor),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: DashboardTheme.oceanMist,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
