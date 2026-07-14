import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:masaratech/core/theme/app_theme.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();

  // إحداثيات خطوط الطول والعرض (GPS) الحقيقية للمحطات والمدن في الجزائر
  final Map<String, LatLng> _cityCoordinates = {
    'الجزائر العاصمة': const LatLng(36.7538, 3.0588),
    'سطيف': const LatLng(36.1901, 5.4137),
    'قسنطينة': const LatLng(36.3650, 6.6147),
    'باتنة': const LatLng(35.5559, 6.1743),
    'بسكرة': const LatLng(34.8504, 5.7282),
    'المسيلة': const LatLng(35.7058, 4.5419),
  };

  // قائمة المسارات البرية الواقعية التي تربط الولايات عبر الطرق الوطنية
  final Map<String, List<LatLng>> _gpsRoutes = {};
  final Map<String, List<LatLng>> _smoothGpsRoutes = {};
  List<String> _routeNames = [];
  
  String _selectedRouteName = 'باتنة - الجزائر العاصمة (عبر سطيف)';
  List<LatLng> _activeGpsPath = [];

  // محاكاة تحرك الحافلة والسرعة
  double _progress = 0.35; // موقع الحافلة الحالي على المسار (0.0 إلى 1.0)
  double _simulatedSpeed = 85.0; // كم/ساعة
  late Timer _movementTimer;
  late Timer _speedTimer;
  final Random _random = Random();

  // تفاصيل الرحلة المحددة
  String _busId = 'TR-101 (سوجرال إكسبريس)';
  String _driverName = 'عمي أحمد الباتني';
  double _driverRating = 4.9;
  String _nextStop = 'محطة المسيلة للراحة';

  // حالة إظهار أو إخفاء البطاقة السفلية
  bool _showBottomCard = true;

  // متغيرات Firestore للتتبع المباشر ديناميكياً
  List<Map<String, dynamic>> _firestoreRoutes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    // 1. تعريف المسارات البرية الواقعية الخام كحالة افتراضية
    _gpsRoutes.addAll({
      'باتنة - الجزائر العاصمة (عبر سطيف)': [
        const LatLng(35.5559, 6.1743), // باتنة
        const LatLng(35.8000, 6.0500), // عين ياقوت
        const LatLng(36.0300, 5.7500), // العلمة
        const LatLng(36.1901, 5.4137), // سطيف
        const LatLng(36.0600, 4.7500), // البرج
        const LatLng(36.3700, 3.9000), // البويرة
        const LatLng(36.6000, 3.4000), // الأخضرية
        const LatLng(36.7538, 3.0588), // الجزائر العاصمة
      ],
      'باتنة - بسكرة': [
        const LatLng(35.5559, 6.1743), // باتنة
        const LatLng(35.3500, 5.9500), // تازولت
        const LatLng(35.1500, 5.7500), // القنطرة
        const LatLng(34.8504, 5.7282), // بسكرة
      ],
      'قسنطينة - باتنة': [
        const LatLng(36.3650, 6.6147), // قسنطينة
        const LatLng(36.0500, 6.4500), // عين مليلة
        const LatLng(35.8000, 6.3000), // عين كرشة
        const LatLng(35.5559, 6.1743), // باتنة
      ],
      'الجزائر العاصمة - باتنة (عبر المسيلة)': [
        const LatLng(36.7538, 3.0588), // الجزائر العاصمة
        const LatLng(36.6000, 3.4000), // الأخضرية
        const LatLng(36.1500, 3.7000), // سور الغزلان
        const LatLng(35.8500, 4.1000), // ونوغة
        const LatLng(35.7058, 4.5419), // المسيلة
        const LatLng(35.6500, 5.0000), // مقرة
        const LatLng(35.6000, 5.5000), // بريكة
        const LatLng(35.5559, 6.1743), // باتنة
      ],
    });

    // 2. توليد منحنيات بيزيه الناعمة لتحسين دقة المسارات على الخريطة
    _gpsRoutes.forEach((key, rawPath) {
      _smoothGpsRoutes[key] = _createSmoothPath(rawPath);
    });
    
    _routeNames = _gpsRoutes.keys.toList();
    _activeGpsPath = _smoothGpsRoutes[_selectedRouteName]!;

    // مؤقت تحديث موقع الحافلة (محاكاة قطع الطريق)
    _movementTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (mounted) {
        setState(() {
          _progress += 0.0005; // حركة بطيئة وثابتة للحافلة
          if (_progress > 1.0) {
            _progress = 0.0; // إعادة الرحلة من البداية
          }
          // تحديث المحطة القادمة حسب النسبة المئوية
          if (_progress < 0.5) {
            _nextStop = _selectedRouteName.contains('المسيلة')
                ? 'محطة المسيلة للراحة'
                : 'محطة سطيف للراحة';
          } else {
            _nextStop = _selectedRouteName.split('-').last.split('(').first.trim();
          }
        });
      }
    });

    // مؤقت محاكاة تذبذب السرعة
    _speedTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          _simulatedSpeed = 80.0 + _random.nextDouble() * 15.0; // بين 80 و 95 كم/ساعة
        });
      }
    });

    // تحميل وبذر المسارات من قاعدة بيانات Firestore
    _loadTrackingRoutes();
  }

  Future<void> _seedDefaultTrackingRoutes() async {
    final ref = FirebaseFirestore.instance.collection('tracking_routes');
    final snapshot = await ref.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      return; // Already seeded
    }

    final defaultRoutes = [
      {
        'routeName': 'باتنة - الجزائر العاصمة (عبر سطيف)',
        'gpsPath': [
          {'lat': 35.5559, 'lng': 6.1743}, // باتنة
          {'lat': 35.8000, 'lng': 6.0500}, // عين ياقوت
          {'lat': 36.0300, 'lng': 5.7500}, // العلمة
          {'lat': 36.1901, 'lng': 5.4137}, // سطيف
          {'lat': 36.0600, 'lng': 4.7500}, // البرج
          {'lat': 36.3700, 'lng': 3.9000}, // البويرة
          {'lat': 36.6000, 'lng': 3.4000}, // الأخضرية
          {'lat': 36.7538, 'lng': 3.0588}, // الجزائر العاصمة
        ],
        'busId': 'TR-101 (سوجرال إكسبريس)',
        'driverName': 'عمي أحمد الباتني',
        'driverRating': 4.9,
        'nextStop': 'محطة سطيف للراحة',
      },
      {
        'routeName': 'باتنة - بسكرة',
        'gpsPath': [
          {'lat': 35.5559, 'lng': 6.1743}, // باتنة
          {'lat': 35.3500, 'lng': 5.9500}, // تازولت
          {'lat': 35.1500, 'lng': 5.7500}, // القنطرة
          {'lat': 34.8504, 'lng': 5.7282}, // بسكرة
        ],
        'busId': 'TR-401 (سوجرال إكسبريس)',
        'driverName': 'خالد مكي',
        'driverRating': 4.8,
        'nextStop': 'محطة القنطرة للراحة',
      },
      {
        'routeName': 'قسنطينة - باتنة',
        'gpsPath': [
          {'lat': 36.3650, 'lng': 6.6147}, // قسنطينة
          {'lat': 36.0500, 'lng': 6.4500}, // عين مليلة
          {'lat': 35.8000, 'lng': 6.3000}, // عين كرشة
          {'lat': 35.5559, 'lng': 6.1743}, // باتنة
        ],
        'busId': 'TR-202 (سوجرال إكسبريس)',
        'driverName': 'عبد القادر بن عيسى',
        'driverRating': 4.6,
        'nextStop': 'محطة عين مليلة',
      },
      {
        'routeName': 'الجزائر العاصمة - باتنة (عبر المسيلة)',
        'gpsPath': [
          {'lat': 36.7538, 'lng': 3.0588}, // الجزائر العاصمة
          {'lat': 36.6000, 'lng': 3.4000}, // الأخضرية
          {'lat': 36.1500, 'lng': 3.7000}, // سور الغزلان
          {'lat': 35.8500, 'lng': 4.1000}, // ونوغة
          {'lat': 35.7058, 'lng': 4.5419}, // المسيلة
          {'lat': 35.6500, 'lng': 5.0000}, // مقرة
          {'lat': 35.6000, 'lng': 5.5000}, // بريكة
          {'lat': 35.5559, 'lng': 6.1743}, // باتنة
        ],
        'busId': 'TR-101 (سوجرال إكسبريس)',
        'driverName': 'عمي أحمد الباتني',
        'driverRating': 4.9,
        'nextStop': 'محطة المسيلة للراحة',
      }
    ];

    final batch = FirebaseFirestore.instance.batch();
    for (var route in defaultRoutes) {
      final docId = (route['routeName'] as String).replaceAll(' ', '_').replaceAll('(', '').replaceAll(')', '');
      final docRef = ref.doc(docId);
      batch.set(docRef, route);
    }
    await batch.commit();
  }

  Future<void> _loadTrackingRoutes() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      await _seedDefaultTrackingRoutes();

      final snapshot = await FirebaseFirestore.instance.collection('tracking_routes').get();
      final routes = snapshot.docs.map((doc) => doc.data()).toList();

      if (mounted) {
        setState(() {
          _firestoreRoutes = routes;
          
          _gpsRoutes.clear();
          _smoothGpsRoutes.clear();
          
          for (var route in routes) {
            final name = route['routeName'] as String;
            final pathList = route['gpsPath'] as List<dynamic>;
            final rawPath = pathList.map((item) {
              final m = item as Map<String, dynamic>;
              return LatLng(
                (m['lat'] as num).toDouble(),
                (m['lng'] as num).toDouble(),
              );
            }).toList();

            _gpsRoutes[name] = rawPath;
            _smoothGpsRoutes[name] = _createSmoothPath(rawPath);
          }

          _routeNames = _gpsRoutes.keys.toList();
          if (_routeNames.contains(_selectedRouteName)) {
            _activeGpsPath = _smoothGpsRoutes[_selectedRouteName]!;
          } else if (_routeNames.isNotEmpty) {
            _selectedRouteName = _routeNames.first;
            _activeGpsPath = _smoothGpsRoutes[_selectedRouteName]!;
          }
          
          final currentRouteData = _firestoreRoutes.firstWhere(
            (r) => r['routeName'] == _selectedRouteName,
            orElse: () => _firestoreRoutes.first,
          );
          
          _busId = currentRouteData['busId'] ?? '';
          _driverName = currentRouteData['driverName'] ?? '';
          _driverRating = (currentRouteData['driverRating'] as num?)?.toDouble() ?? 0.0;
          _nextStop = currentRouteData['nextStop'] ?? '';
          
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading tracking routes: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // توليد مسار منحني ناعم من خلال استيفاء نقاط بيزيه الرباعية
  List<LatLng> _createSmoothPath(List<LatLng> rawPath) {
    List<LatLng> smoothPath = [];
    if (rawPath.length < 2) return rawPath;

    for (int i = 0; i < rawPath.length - 1; i++) {
      LatLng from = rawPath[i];
      LatLng to = rawPath[i + 1];
      
      // حساب نقطة التحكم لثني الخط
      double midLat = (from.latitude + to.latitude) / 2;
      double midLng = (from.longitude + to.longitude) / 2;
      
      double diffLat = to.latitude - from.latitude;
      double diffLng = to.longitude - from.longitude;
      
      // متجه عمودي لإزاحة نقطة المنتصف وإنتاج انحناء واقعي
      LatLng control = LatLng(midLat - diffLng * 0.06, midLng + diffLat * 0.06);
      
      // استيفاء 15 نقطة لكل مقطع طريق
      for (int step = 0; step <= 15; step++) {
        double t = step / 15;
        double lat = (1 - t) * (1 - t) * from.latitude + 2 * (1 - t) * t * control.latitude + t * t * to.latitude;
        double lng = (1 - t) * (1 - t) * from.longitude + 2 * (1 - t) * t * control.longitude + t * t * to.longitude;
        smoothPath.add(LatLng(lat, lng));
      }
    }
    return smoothPath;
  }

  @override
  void dispose() {
    _movementTimer.cancel();
    _speedTimer.cancel();
    super.dispose();
  }

  // تغيير مسار الرحلة المتتبعة وتحديث الكاميرا
  void _changeRoute(String newRoute) {
    setState(() {
      _selectedRouteName = newRoute;
      _activeGpsPath = _smoothGpsRoutes[newRoute]!;
      _progress = 0.15; // البدء من البداية للرحلة الجديدة
      
      final routeData = _firestoreRoutes.firstWhere(
        (r) => r['routeName'] == newRoute,
        orElse: () => <String, dynamic>{},
      );
      
      if (routeData.isNotEmpty) {
        _busId = routeData['busId'] ?? '';
        _driverName = routeData['driverName'] ?? '';
        _driverRating = (routeData['driverRating'] as num?)?.toDouble() ?? 0.0;
        _nextStop = routeData['nextStop'] ?? '';
      } else {
        // Fallback static lookup
        if (newRoute.contains('بسكرة')) {
          _busId = 'TR-401 (سوجرال إكسبريس)';
          _driverName = 'خالد مكي';
          _driverRating = 4.8;
        } else if (newRoute.contains('قسنطينة')) {
          _busId = 'TR-202 (سوجرال إكسبريس)';
          _driverName = 'عبد القادر بن عيسى';
          _driverRating = 4.6;
        } else {
          _busId = 'TR-101 (سوجرال إكسبريس)';
          _driverName = 'عمي أحمد الباتني';
          _driverRating = 4.9;
        }
      }
    });

    // تحريك الكاميرا إلى نقطة بداية الرحلة الجديدة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(_activeGpsPath.first, 8.5);
    });
  }

  // إعادة تركيز الكاميرا على موقع الحافلة الحالي
  void _recenterMap() {
    final busPos = _calculateBusLatLng();
    _mapController.move(busPos, _mapController.camera.zoom);
  }

  // تكبير وتصغير الخريطة
  void _zoomIn() {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 0.5);
  }

  void _zoomOut() {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 0.5);
  }

  // حساب موقع الحافلة الجغرافي بالـ GPS بناءً على نسبة التقدم والمسار النشط المنحني
  LatLng _calculateBusLatLng() {
    if (_activeGpsPath.isEmpty) return const LatLng(35.5559, 6.1743);
    if (_activeGpsPath.length == 1) return _activeGpsPath.first;

    int segmentsCount = _activeGpsPath.length - 1;
    double segmentLength = 1.0 / segmentsCount;

    int currentSegment = (_progress / segmentLength).floor();
    if (currentSegment >= segmentsCount) currentSegment = segmentsCount - 1;

    double segmentProgress = (_progress - (currentSegment * segmentLength)) / segmentLength;

    LatLng start = _activeGpsPath[currentSegment];
    LatLng end = _activeGpsPath[currentSegment + 1];

    double lat = start.latitude + (end.latitude - start.latitude) * segmentProgress;
    double lng = start.longitude + (end.longitude - start.longitude) * segmentProgress;

    return LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    final busLatLng = _calculateBusLatLng();

    // استخراج محطتي البداية والنهاية للمسار الفعلي لتخصيص دبابيس مميزة
    final rawRoute = _gpsRoutes[_selectedRouteName]!;
    final startLatLng = rawRoute.first;
    final endLatLng = rawRoute.last;

    // تجهيز الماركرات لجميع الولايات بأشكال دبابيس ومحطات احترافية
    final cityMarkers = _cityCoordinates.entries.map((entry) {
      final name = entry.key;
      final coords = entry.value;
      
      final isStart = coords.latitude == startLatLng.latitude && coords.longitude == startLatLng.longitude;
      final isEnd = coords.latitude == endLatLng.latitude && coords.longitude == endLatLng.longitude;
      final isIntermediate = _selectedRouteName.contains(name) && !isStart && !isEnd;
      final isUnrelated = !_selectedRouteName.contains(name);

      // تحديد ستايل الدبوس حسب موقعه في المسار
      Color pinColor;
      IconData pinIcon;
      double pinSize;
      String labelSuffix = '';

      if (isStart) {
        pinColor = AppTheme.oceanMist;
        pinIcon = Icons.play_circle_fill_rounded;
        pinSize = 20.0;
        labelSuffix = ' (الانطلاق)';
      } else if (isEnd) {
        pinColor = AppTheme.primaryColor;
        pinIcon = Icons.flag_rounded;
        pinSize = 22.0;
        labelSuffix = ' (الوصول)';
      } else if (isIntermediate) {
        pinColor = AppTheme.secondaryColor;
        pinIcon = Icons.radio_button_checked_rounded;
        pinSize = 14.0;
      } else {
        // المدن غير المرتبطة بالمسار تكون باهتة وصغيرة جداً
        pinColor = Colors.grey.shade400;
        pinIcon = Icons.circle;
        pinSize = 8.0;
      }

      return Marker(
        point: coords,
        width: 120,
        height: 65,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // اسم الولاية فوق الماركر
            if (!isUnrelated)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1.5)),
                  ],
                ),
                child: Text(
                  '$name$labelSuffix',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: isEnd ? AppTheme.primaryColor : AppTheme.textPrimaryColor,
                  ),
                ),
              ),
            const SizedBox(height: 2),
            // الدبوس أو النقطة المضيئة
            Icon(
              pinIcon,
              color: pinColor,
              size: pinSize,
            ),
          ],
        ),
      );
    }).toList();

    // إضافة ماركر الحافلة التفاعلي النابض
    final busMarker = Marker(
      point: busLatLng,
      width: 54,
      height: 54,
      child: const PulsingBusMarker(),
    );

    return Scaffold(
      body: Stack(
        children: [
          // 1. خريطة OpenStreetMap الحقيقية التفاعلية بالكامل
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: LatLng(35.9000, 4.6000), // مركز شمال الجزائر
              initialZoom: 8.0,
              minZoom: 6.0,
              maxZoom: 16.0,
            ),
            children: [
              // طبقة مربعات الخريطة (OSM Map Tiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'dz.masaratech.app',
              ),
              // طبقة خطوط المسار بالـ Polyline (شكل المسارات السابقة مع بقاء الخريطة)
              PolylineLayer(
                polylines: [
                  // 1. رسم كافة المسارات الأخرى بالرمادي الخفيف في الخلفية لتعطي طابع الشبكة
                  for (var routeEntry in _smoothGpsRoutes.entries)
                    if (routeEntry.key != _selectedRouteName)
                      Polyline(
                        points: routeEntry.value,
                        strokeWidth: 2.5,
                        color: Colors.grey.shade400.withAlpha(150),
                      ),
                  // 2. رسم المسار النشط باللون المضيء المعتمد (Ocean Mist) في المقدمة مع إطار كحلي وبشكل احترافي جداً
                  Polyline(
                    points: _activeGpsPath,
                    strokeWidth: 6.0,
                    color: AppTheme.oceanMist,
                    borderColor: AppTheme.primaryColor.withAlpha(180),
                    borderStrokeWidth: 1.8,
                  ),
                ],
              ),
              // طبقة الولايات والحافلة
              MarkerLayer(
                markers: [...cityMarkers, busMarker],
              ),
            ],
          ),

          // 2. الشريط العائم العلوي لاختيار وتفاصيل الرحلة
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 20,
            right: 20,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  children: [
                    const Icon(Icons.gps_fixed, color: AppTheme.oceanMist),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                'رحلة التتبع النشطة',
                                style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: AppTheme.textSecondaryColor),
                              ),
                              if (_isLoading) ...[
                                const SizedBox(width: 8),
                                const SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.oceanMist),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedRouteName,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
                              style: GoogleFonts.ibmPlexSansArabic(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                              items: _routeNames.map((name) {
                                return DropdownMenuItem<String>(
                                  value: name,
                                  child: Text(name),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) _changeRoute(val);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. أزرار التحكم العائمة الجانبية بالخريطة (تكبير/تصغير/تركيز)
          Positioned(
            right: 20,
            top: MediaQuery.of(context).size.height * 0.28,
            child: Column(
              children: [
                _buildFloatingButton(
                  icon: Icons.add,
                  onPressed: _zoomIn,
                ),
                const SizedBox(height: 10),
                _buildFloatingButton(
                  icon: Icons.remove,
                  onPressed: _zoomOut,
                ),
                const SizedBox(height: 10),
                _buildFloatingButton(
                  icon: Icons.my_location,
                  onPressed: _recenterMap,
                ),
              ],
            ),
          ),

          // 4. لوحة الإحصائيات والمعلومات السفلية العائمة (قابلة للطي والانزلاق)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            bottom: _showBottomCard ? 128 : -280, // تنزلق خارج الشاشة عند الإخفاء (مرفوعة لتفادي التداخل مع الناف بار)
            left: 20,
            right: 20,
            child: Card(
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // مقبض سحب للطي
                    Center(
                      child: InkWell(
                        onTap: () => setState(() => _showBottomCard = false),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // العنوان والسرعة الحالية
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _busId,
                              style: GoogleFonts.ibmPlexSansArabic(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'مباشر • على الطريق',
                                  style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // عداد السرعة المحاكي الجذاب
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.speed, color: AppTheme.primaryColor, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${_simulatedSpeed.toInt()} كم/س',
                                style: GoogleFonts.ibmPlexSansArabic(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, thickness: 0.5),
                    const SizedBox(height: 16),

                    // إحصائيات الرحلة (الوصول المتوقع والمحطة القادمة)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMetricItem('المسافة المتبقية', '${((1.0 - _progress) * 420).toInt()} كم', Icons.space_bar),
                        _buildMetricItem('المحطة القادمة', _nextStop, Icons.restaurant),
                        _buildMetricItem('وقت الوصول المقدر', 'بعد ${((1.0 - _progress) * 5.5 * 60).toInt()} د', Icons.access_time),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, thickness: 0.5),
                    const SizedBox(height: 16),

                    // ملف السائق المسؤول وخيار الاتصال السريع
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppTheme.oceanMist.withAlpha(40),
                          child: const Icon(Icons.person, color: AppTheme.oceanMist, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _driverName,
                                style: GoogleFonts.ibmPlexSansArabic(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    _driverRating.toString(),
                                    style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryColor),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.phone_in_talk, color: AppTheme.oceanMist),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'جاري الاتصال بالسائق $_driverName لرحلتك...',
                                  style: GoogleFonts.ibmPlexSansArabic(),
                                ),
                                backgroundColor: AppTheme.primaryColor,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 5. زر إظهار لوحة التفاصيل العائمة عندما تكون مغلقة/مطوية
          if (!_showBottomCard)
            Positioned(
              bottom: 128,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => setState(() => _showBottomCard = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withAlpha(80),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'عرض تفاصيل الرحلة',
                          style: GoogleFonts.ibmPlexSansArabic(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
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

  Widget _buildFloatingButton({required IconData icon, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: AppTheme.primaryColor, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppTheme.secondaryColor, size: 16),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 9, color: AppTheme.textSecondaryColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ويدجت ماركر الحافلة النابض بنعومة (Ripple Animated Effect)
class PulsingBusMarker extends StatefulWidget {
  const PulsingBusMarker({super.key});

  @override
  State<PulsingBusMarker> createState() => _PulsingBusMarkerState();
}

class _PulsingBusMarkerState extends State<PulsingBusMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // النبضة الخارجية الكبرى المتلاشية
            Transform.scale(
              scale: 1.0 + _controller.value * 1.6,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.oceanMist.withAlpha((255 * (1.0 - _controller.value)).toInt()),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // النبضة الداخلية
            Transform.scale(
              scale: 1.0 + (_controller.value > 0.5 ? (_controller.value - 0.5) * 1.2 : 0.0),
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: AppTheme.oceanMist.withAlpha((128 * (1.0 - _controller.value)).toInt()),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // كائن الحافلة المركزي الصلب
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: AppTheme.oceanMist,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 1.5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.directions_bus_rounded,
                size: 9,
                color: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }
}
