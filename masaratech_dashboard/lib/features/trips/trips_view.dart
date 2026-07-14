import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/dashboard_theme.dart';

class TripsView extends StatefulWidget {
  const TripsView({super.key});

  @override
  State<TripsView> createState() => _TripsViewState();
}

class _TripsViewState extends State<TripsView> {
  List<Map<String, dynamic>> _tripsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTrips();
  }

  Future<void> _seedDefaultTrips() async {
    final ref = FirebaseFirestore.instance.collection('trips');
    
    final mockTripsData = [
      {
        'id': 'TR-101',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.8,
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '06:00',
        'arrivalTime': '11:30',
        'duration': '5س و 30د',
        'basePrice': 1500.0,
        'dynamicPrice': 1200.0,
        'remainingSeats': 3,
        'busType': 'حافلة VIP مكيفة - إنترنت مجاني',
        'dealTag': 'خصم الإشغال المبكر 20%',
        'busCondition': 'ممتازة (شبه جديدة)',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'عمي أحمد الباتني',
        'driverRating': 4.9,
      },
      {
        'id': 'TR-102',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.2,
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '08:30',
        'arrivalTime': '14:00',
        'duration': '5س و 30د',
        'basePrice': 1200.0,
        'dynamicPrice': 1200.0,
        'remainingSeats': 24,
        'busType': 'حافلة مكيفة مريحة',
        'dealTag': 'سعر ثابت',
        'busCondition': 'جيدة جداً',
        'hasWifi': true,
        'hasTv': false,
        'stopsForRest': true,
        'driverName': 'سليم السطايفي',
        'driverRating': 4.1,
      },
      {
        'id': 'TR-201',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.7,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'قسنطينة (محطة قدور بلقاسم)',
        'departureTime': '07:00',
        'arrivalTime': '08:30',
        'duration': '1س و 30د',
        'basePrice': 500.0,
        'dynamicPrice': 450.0,
        'remainingSeats': 8,
        'busType': 'حافلة مكيفة سريعة',
        'dealTag': 'أسرع مسار للشرق',
        'busCondition': 'ممتازة',
        'hasWifi': false,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'رباح القسنطيني',
        'driverRating': 4.8,
      },
      {
        'id': 'TR-401',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.9,
        'origin': 'باتنة (محطة مسافرين وسط المدينة)',
        'destination': 'بسكرة (محطة الزيبان)',
        'departureTime': '09:00',
        'arrivalTime': '10:45',
        'duration': '1س و 45د',
        'basePrice': 400.0,
        'dynamicPrice': 400.0,
        'remainingSeats': 12,
        'busType': 'حافلة VIP مكيفة فائقة السرعة',
        'dealTag': 'مباشر بدون توقف',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'خالد مكي',
        'driverRating': 4.8,
      },
      {
        'id': 'TR-501',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.5,
        'origin': 'الجزائر العاصمة (محطة خروبة البرية)',
        'destination': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'departureTime': '14:30',
        'arrivalTime': '20:00',
        'duration': '5س و 30د',
        'basePrice': 1300.0,
        'dynamicPrice': 1300.0,
        'remainingSeats': 32,
        'busType': 'حافلة VIP مكيفة - شاشات خلفية',
        'dealTag': 'رحلة المساء المريحة',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'فريد البويري',
        'driverRating': 4.6,
      }
    ];

    final batch = FirebaseFirestore.instance.batch();
    for (var trip in mockTripsData) {
      final docRef = ref.doc(trip['id'] as String);
      batch.set(docRef, trip);
    }
    await batch.commit();
  }

  Future<void> _fetchTrips() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance.collection('trips').get();
      
      if (snapshot.docs.isEmpty) {
        // بذر الخطوط الافتراضية إذا كانت قاعدة البيانات فارغة لتظهر تلقائياً
        await _seedDefaultTrips();
        final newSnapshot = await FirebaseFirestore.instance.collection('trips').get();
        final list = newSnapshot.docs.map((doc) {
          final data = doc.data();
          data['docId'] = doc.id;
          return data;
        }).toList();

        if (mounted) {
          setState(() {
            _tripsList = list;
            _isLoading = false;
          });
        }
        return;
      }

      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        data['docId'] = doc.id;
        return data;
      }).toList();

      if (mounted) {
        setState(() {
          _tripsList = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching trips: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteTrip(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('trips').doc(docId).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف الرحلة بنجاح!'),
          backgroundColor: DashboardTheme.oceanMist,
        ),
      );
      _fetchTrips();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء الحذف: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showAddTripDialog() {
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController();
    final companyController = TextEditingController(text: 'سوجرال إكسبريس (Sogral Express)');
    final originController = TextEditingController();
    final destinationController = TextEditingController();
    final departureController = TextEditingController(text: '08:00');
    final arrivalController = TextEditingController(text: '12:00');
    final durationController = TextEditingController(text: '4س و 0د');
    final priceController = TextEditingController(text: '800');
    final seatsController = TextEditingController(text: '45');
    final busTypeController = TextEditingController(text: 'حافلة VIP مكيفة');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'إضافة رحلة / خط نقل جديد',
            style: TextStyle(fontWeight: FontWeight.bold, color: DashboardTheme.yaleBlue),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: SizedBox(
                width: 500,
                child: Column(
                  children: [
                    TextFormField(
                      controller: idController,
                      decoration: const InputDecoration(labelText: 'معرف الرحلة (مثال: TR-501)'),
                      validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: companyController,
                      decoration: const InputDecoration(labelText: 'اسم شركة النقل / الحافلة'),
                      validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: originController,
                            decoration: const InputDecoration(labelText: 'نقطة الانطلاق (من)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: destinationController,
                            decoration: const InputDecoration(labelText: 'نقطة الوصول (إلى)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: departureController,
                            decoration: const InputDecoration(labelText: 'وقت المغادرة (Departure)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: arrivalController,
                            decoration: const InputDecoration(labelText: 'وقت الوصول (Arrival)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: durationController,
                            decoration: const InputDecoration(labelText: 'مدة الرحلة (مثال: 3س و 30د)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: priceController,
                            decoration: const InputDecoration(labelText: 'سعر التذكرة الأساسي (د.ج)'),
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: seatsController,
                            decoration: const InputDecoration(labelText: 'عدد المقاعد الشاغرة'),
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: busTypeController,
                            decoration: const InputDecoration(labelText: 'نوع ومواصفات الحافلة'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final id = idController.text.trim();
                  final price = double.tryParse(priceController.text.trim()) ?? 800.0;
                  final seats = int.tryParse(seatsController.text.trim()) ?? 45;

                  try {
                    await FirebaseFirestore.instance.collection('trips').doc(id).set({
                      'id': id,
                      'companyName': companyController.text.trim(),
                      'rating': 4.8,
                      'origin': originController.text.trim(),
                      'destination': destinationController.text.trim(),
                      'departureTime': departureController.text.trim(),
                      'arrivalTime': arrivalController.text.trim(),
                      'duration': durationController.text.trim(),
                      'basePrice': price,
                      'dynamicPrice': price,
                      'remainingSeats': seats,
                      'busType': busTypeController.text.trim(),
                      'dealTag': 'مباشر',
                      'busCondition': 'ممتازة',
                      'hasWifi': true,
                      'hasTv': true,
                      'stopsForRest': true,
                      'driverName': 'سائق مسجل',
                      'driverRating': 4.8,
                    });

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إضافة خط النقل الجديد بنجاح!'),
                          backgroundColor: DashboardTheme.oceanMist,
                        ),
                      );
                      _fetchTrips();
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('حدث خطأ أثناء الإضافة: $e'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: DashboardTheme.yaleBlue),
              child: const Text('حفظ وإضافة', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showEditTripDialog(Map<String, dynamic> trip) {
    final formKey = GlobalKey<FormState>();
    final companyController = TextEditingController(text: trip['companyName']?.toString() ?? '');
    final originController = TextEditingController(text: trip['origin']?.toString() ?? '');
    final destinationController = TextEditingController(text: trip['destination']?.toString() ?? '');
    final departureController = TextEditingController(text: trip['departureTime']?.toString() ?? '');
    final arrivalController = TextEditingController(text: trip['arrivalTime']?.toString() ?? '');
    final durationController = TextEditingController(text: trip['duration']?.toString() ?? '');
    final priceController = TextEditingController(text: (trip['basePrice'] as num?)?.toStringAsFixed(0) ?? '800');
    final seatsController = TextEditingController(text: trip['remainingSeats']?.toString() ?? '45');
    final busTypeController = TextEditingController(text: trip['busType']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'تعديل الرحلة: ${trip['id']}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: DashboardTheme.yaleBlue),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: SizedBox(
                width: 500,
                child: Column(
                  children: [
                    TextFormField(
                      controller: companyController,
                      decoration: const InputDecoration(labelText: 'اسم شركة النقل / الحافلة'),
                      validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: originController,
                            decoration: const InputDecoration(labelText: 'نقطة الانطلاق (من)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: destinationController,
                            decoration: const InputDecoration(labelText: 'نقطة الوصول (إلى)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: departureController,
                            decoration: const InputDecoration(labelText: 'وقت المغادرة (Departure)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: arrivalController,
                            decoration: const InputDecoration(labelText: 'وقت الوصول (Arrival)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: durationController,
                            decoration: const InputDecoration(labelText: 'مدة الرحلة (مثال: 3س و 30د)'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: priceController,
                            decoration: const InputDecoration(labelText: 'سعر التذكرة الأساسي (د.ج)'),
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: seatsController,
                            decoration: const InputDecoration(labelText: 'عدد المقاعد الشاغرة'),
                            keyboardType: TextInputType.number,
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: busTypeController,
                            decoration: const InputDecoration(labelText: 'نوع ومواصفات الحافلة'),
                            validator: (val) => val == null || val.isEmpty ? 'مطلوب' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final price = double.tryParse(priceController.text.trim()) ?? 800.0;
                  final seats = int.tryParse(seatsController.text.trim()) ?? 45;

                  try {
                    await FirebaseFirestore.instance.collection('trips').doc(trip['docId'] as String).update({
                      'companyName': companyController.text.trim(),
                      'origin': originController.text.trim(),
                      'destination': destinationController.text.trim(),
                      'departureTime': departureController.text.trim(),
                      'arrivalTime': arrivalController.text.trim(),
                      'duration': durationController.text.trim(),
                      'basePrice': price,
                      'dynamicPrice': price,
                      'remainingSeats': seats,
                      'busType': busTypeController.text.trim(),
                    });

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديث بيانات الرحلة بنجاح!'),
                          backgroundColor: DashboardTheme.oceanMist,
                        ),
                      );
                      _fetchTrips();
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('حدث خطأ أثناء التحديث: $e'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: DashboardTheme.yaleBlue),
              child: const Text('حفظ التعديلات', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardTheme.alabasterGrey,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTripDialog,
        backgroundColor: DashboardTheme.yaleBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('إضافة رحلة جديدة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DashboardTheme.yaleBlue))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'قائمة الرحلات الوطنية وخطوط النقل المسجلة',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: DashboardTheme.yaleBlue),
                          ),
                          IconButton(
                            onPressed: _fetchTrips,
                            icon: const Icon(Icons.refresh_rounded, color: DashboardTheme.yaleBlue),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 380,
                            mainAxisExtent: 220,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: _tripsList.length,
                          itemBuilder: (context, index) {
                            final trip = _tripsList[index];
                            final origin = trip['origin']?.toString() ?? '';
                            final dest = trip['destination']?.toString() ?? '';
                            final depTime = trip['departureTime']?.toString() ?? '';
                            final arrTime = trip['arrivalTime']?.toString() ?? '';
                            final busType = trip['busType']?.toString() ?? 'حافلة VIP';
                            final price = (trip['basePrice'] as num?)?.toDouble() ?? 800.0;
                            final seats = trip['remainingSeats'] ?? 45;

                            return Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.0),
                                side: BorderSide(color: Colors.grey.shade200, width: 1),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: DashboardTheme.yaleBlue.withAlpha(20),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            trip['id']?.toString() ?? '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: DashboardTheme.yaleBlue,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          onPressed: () => _showEditTripDialog(trip),
                                          icon: const Icon(Icons.edit_outlined, color: DashboardTheme.balticBlue, size: 20),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          onPressed: () => _deleteTrip(trip['docId'] as String),
                                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '$origin ← $dest',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: DashboardTheme.yaleBlue,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, size: 14, color: DashboardTheme.textSecondaryColor),
                                        const SizedBox(width: 6),
                                        Text(
                                          'انطلاق $depTime | وصول $arrTime',
                                          style: const TextStyle(fontSize: 12, color: DashboardTheme.textSecondaryColor),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      busType,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11, color: DashboardTheme.textSecondaryColor),
                                    ),
                                    const Spacer(),
                                    const Divider(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${price.toStringAsFixed(0)} د.ج',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: DashboardTheme.oceanMist,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: DashboardTheme.oceanMist.withAlpha(20),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '$seats مقعد شاغر',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: DashboardTheme.oceanMist,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
