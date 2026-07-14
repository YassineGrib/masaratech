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
    
    // مسح الرحلات السابقة لضمان التوافق التام مع ملف line.md
    final existing = await ref.get();
    final deleteBatch = FirebaseFirestore.instance.batch();
    for (var doc in existing.docs) {
      deleteBatch.delete(doc.reference);
    }
    await deleteBatch.commit();

    final mockTripsData = [
      {
        'id': 'TR-701',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.6,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '06:30',
        'arrivalTime': '11:00',
        'duration': '4س و 30د',
        'basePrice': 1200.0,
        'dynamicPrice': 1200.0,
        'remainingSeats': 12,
        'busType': 'حافلة: 00092.408.05//00096.411.05',
        'dealTag': 'سطيف / بوعريريج / البويرة',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'بوضرسة نبيل',
        'driverRating': 4.7,
      },
      {
        'id': 'TR-702',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.5,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '08:30',
        'arrivalTime': '13:00',
        'duration': '4س و 30د',
        'basePrice': 1200.0,
        'dynamicPrice': 1200.0,
        'remainingSeats': 18,
        'busType': 'حافلة: 00270.412.05/00064.415.05',
        'dealTag': 'سطيف / بوعريريج / البويرة',
        'busCondition': 'جيدة جداً',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'حويشي فريد',
        'driverRating': 4.5,
      },
      {
        'id': 'TR-703',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.7,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'الجزائر العاصمة (محطة خروبة البرية)',
        'departureTime': '13:30',
        'arrivalTime': '18:00',
        'duration': '4س و 30د',
        'basePrice': 1200.0,
        'dynamicPrice': 1100.0,
        'remainingSeats': 9,
        'busType': 'حافلة: 00387.408.05/00322.408.05',
        'dealTag': 'سطيف / بوعريريج / البويرة',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'مزياني عبد المليك',
        'driverRating': 4.8,
      },
      {
        'id': 'TR-704',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.4,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'قسنطينة (محطة قدور بلقاسم)',
        'departureTime': '05:00',
        'arrivalTime': '08:30',
        'duration': '3س و 30د',
        'basePrice': 400.0,
        'dynamicPrice': 400.0,
        'remainingSeats': 15,
        'busType': 'حافلة: 07956.408.19',
        'dealTag': 'فسديس / جرمة / عين ياقوت / عين مليلة',
        'busCondition': 'جيدة جداً',
        'hasWifi': false,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'بلخيري يوسف',
        'driverRating': 4.3,
      },
      {
        'id': 'TR-705',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.3,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'قسنطينة (محطة قدور بلقاسم)',
        'departureTime': '05:40',
        'arrivalTime': '09:10',
        'duration': '3س و 30د',
        'basePrice': 400.0,
        'dynamicPrice': 400.0,
        'remainingSeats': 22,
        'busType': 'حافلة: 000451.408.05',
        'dealTag': 'فسديس / جرمة / عين ياقوت / عين مليلة',
        'busCondition': 'جيدة',
        'hasWifi': false,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'شارف خالد',
        'driverRating': 4.4,
      },
      {
        'id': 'TR-706',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.6,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'قسنطينة (محطة قدور بلقاسم)',
        'departureTime': '06:00',
        'arrivalTime': '09:30',
        'duration': '3س و 30د',
        'basePrice': 400.0,
        'dynamicPrice': 380.0,
        'remainingSeats': 7,
        'busType': 'حافلة: 00108.411.05',
        'dealTag': 'فسديس / جرمة / عين ياقوت / عين مليلة',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'تيميزار يوسف',
        'driverRating': 4.7,
      },
      {
        'id': 'TR-707',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.5,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'سطيف (المحطة البرية صوالح)',
        'departureTime': '05:20',
        'arrivalTime': '08:20',
        'duration': '3س و 00د',
        'basePrice': 500.0,
        'dynamicPrice': 500.0,
        'remainingSeats': 16,
        'busType': 'حافلة: 00042.408.05',
        'dealTag': 'عين جاسر / أم العجول / حمام السخنة / رمادة / قجال',
        'busCondition': 'جيدة جداً',
        'hasWifi': false,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'خلالي إسماعيل',
        'driverRating': 4.5,
      },
      {
        'id': 'TR-708',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.2,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'سطيف (المحطة البرية صوالح)',
        'departureTime': '05:30',
        'arrivalTime': '08:30',
        'duration': '3س و 00د',
        'basePrice': 500.0,
        'dynamicPrice': 500.0,
        'remainingSeats': 25,
        'busType': 'حافلة: 00078.412.05',
        'dealTag': 'عين جاسر / أم العجول / حمام السخنة / رمادة / قجال',
        'busCondition': 'جيدة',
        'hasWifi': false,
        'hasTv': false,
        'stopsForRest': true,
        'driverName': 'زياني حكيم',
        'driverRating': 4.1,
      },
      {
        'id': 'TR-709',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.6,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'سطيف (المحطة البرية صوالح)',
        'departureTime': '05:40',
        'arrivalTime': '08:40',
        'duration': '3س و 00د',
        'basePrice': 500.0,
        'dynamicPrice': 480.0,
        'remainingSeats': 11,
        'busType': 'حافلة: 00169.406.05',
        'dealTag': 'عين جاسر / أم العجول / حمام السخنة / رمادة / قجال',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': true,
        'driverName': 'بن سالم عبد الحميد',
        'driverRating': 4.7,
      },
      {
        'id': 'TR-710',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.3,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'عين مليلة',
        'departureTime': '05:58',
        'arrivalTime': '07:58',
        'duration': '2س و 00د',
        'basePrice': 250.0,
        'dynamicPrice': 250.0,
        'remainingSeats': 14,
        'busType': 'حافلة: 00109.407.05',
        'dealTag': 'فيسديس / جرمة / عين ياقوت',
        'busCondition': 'جيدة جداً',
        'hasWifi': false,
        'hasTv': false,
        'stopsForRest': false,
        'driverName': 'بن حيرش نجيب',
        'driverRating': 4.2,
      },
      {
        'id': 'TR-711',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.4,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'عين مليلة',
        'departureTime': '06:05',
        'arrivalTime': '08:05',
        'duration': '2س و 00د',
        'basePrice': 250.0,
        'dynamicPrice': 250.0,
        'remainingSeats': 18,
        'busType': 'حافلة: 00070.412.05',
        'dealTag': 'فيسديس / جرمة / عين ياقوت',
        'busCondition': 'جيدة',
        'hasWifi': false,
        'hasTv': false,
        'stopsForRest': false,
        'driverName': 'سماعيل صادق',
        'driverRating': 4.5,
      },
      {
        'id': 'TR-712',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.5,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'عين مليلة',
        'departureTime': '06:12',
        'arrivalTime': '08:12',
        'duration': '2س و 00د',
        'basePrice': 250.0,
        'dynamicPrice': 220.0,
        'remainingSeats': 5,
        'busType': 'حافلة: 000102.415.05',
        'dealTag': 'فيسديس / جرمة / عين ياقوت',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': true,
        'stopsForRest': false,
        'driverName': 'بوقرن الطاهر',
        'driverRating': 4.6,
      },
      {
        'id': 'TR-713',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.2,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'اريس',
        'departureTime': '05:00',
        'arrivalTime': '06:00',
        'duration': '1س و 00د',
        'basePrice': 150.0,
        'dynamicPrice': 150.0,
        'remainingSeats': 20,
        'busType': 'حافلة خط الأوراس',
        'dealTag': 'تازولت / مركونة / وادي الطاقة / تزكوت وعين الطين',
        'busCondition': 'جيدة',
        'hasWifi': false,
        'hasTv': false,
        'stopsForRest': false,
        'driverName': 'يزة مصطفى',
        'driverRating': 4.3,
      },
      {
        'id': 'TR-714',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.3,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'اريس',
        'departureTime': '05:10',
        'arrivalTime': '06:10',
        'duration': '1س و 00د',
        'basePrice': 150.0,
        'dynamicPrice': 150.0,
        'remainingSeats': 24,
        'busType': 'حافلة خط الأوراس',
        'dealTag': 'تازولت / مركونة / وادي الطاقة / تزكوت وعين الطين',
        'busCondition': 'جيدة',
        'hasWifi': false,
        'hasTv': false,
        'stopsForRest': false,
        'driverName': 'بوقبال لزهر',
        'driverRating': 4.2,
      },
      {
        'id': 'TR-715',
        'companyName': 'سوجرال إكسبريس (Sogral Express)',
        'rating': 4.5,
        'origin': 'باتنة (المحطة البرية الشهيد محمد عرعار)',
        'destination': 'اريس',
        'departureTime': '05:20',
        'arrivalTime': '06:20',
        'duration': '1س و 00د',
        'basePrice': 150.0,
        'dynamicPrice': 155.0,
        'remainingSeats': 8,
        'busType': 'حافلة خط الأوراس',
        'dealTag': 'تازولت / مركونة / وادي الطاقة / تزكوت وعين الطين',
        'busCondition': 'ممتازة',
        'hasWifi': true,
        'hasTv': false,
        'stopsForRest': false,
        'driverName': 'بن ضيف الله العلمي',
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
      final hasLineMdTrips = snapshot.docs.any((doc) => doc.id.startsWith('TR-7'));
      
      if (snapshot.docs.isEmpty || !hasLineMdTrips) {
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
