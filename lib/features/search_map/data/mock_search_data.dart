// كلاس يمثل الرحلة الافتراضية لعرض البيانات التجريبية (Seed Data)
class MockTrip {
  final String id;
  final String companyName;
  final double rating;
  final String origin;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final double basePrice;
  final double dynamicPrice;
  final int remainingSeats;
  final String busType;
  final String dealTag;
  
  // الحقول الجديدة المضافة كطلب المستخدم لتفاصيل أكثر عن الحافلة والرحلة والسائق
  final String busCondition; // حالة الحافلة (مثال: ممتازة، جيدة جداً)
  final bool hasWifi; // هل تتوفر على واي فاي
  final bool hasTv; // هل تتوفر على تلفاز
  final bool stopsForRest; // هل تتوقف للراحة في الطريق
  final String driverName; // اسم السائق
  final double driverRating; // تقييم السائق

  const MockTrip({
    required this.id,
    required this.companyName,
    required this.rating,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.basePrice,
    required this.dynamicPrice,
    required this.remainingSeats,
    required this.busType,
    required this.dealTag,
    required this.busCondition,
    required this.hasWifi,
    required this.hasTv,
    required this.stopsForRest,
    required this.driverName,
    required this.driverRating,
  });
}

class MockSearchData {
  MockSearchData._();

  // قائمة الولايات والمحطات الجزائرية للبحث (تركيز خاص على باتنة والمحيط الشرقي والأوراس)
  static const List<Map<String, String>> algerianCities = [
    {'ar': 'باتنة (محطة مسافرين وسط المدينة)', 'en': 'Batna (Center Station)'},
    {'ar': 'قسنطينة (محطة قدور بلقاسم)', 'en': 'Constantine (Kaddour Belkacem)'},
    {'ar': 'سطيف (المحطة البرية صوالح)', 'en': 'Setif (Sualeh Station)'},
    {'ar': 'بسكرة (محطة الزيبان)', 'en': 'Biskra (Ziban Station)'},
    {'ar': 'خنشلة (المحطة البرية الجديدة)', 'en': 'Khenchela (New Station)'},
    {'ar': 'أم البواقي (محطة الهضاب)', 'en': 'Oum El Bouaghi (Highlands Station)'},
    {'ar': 'المسيلة (محطة الحضنة البرية)', 'en': 'M\'Sila (Hodna Station)'},
    {'ar': 'قالمة (محطة رابح بيطاط)', 'en': 'Guelma (Rabah Bitat)'},
    {'ar': 'تبسة (محطة باب الشريعة)', 'en': 'Tebessa (Bab Sharia)'},
    {'ar': 'الجزائر العاصمة (محطة خروبة البرية)', 'en': 'Algiers (Caroubier Station)'},
    {'ar': 'وهران (محطة الباهية)', 'en': 'Oran (El Bahia)'},
    {'ar': 'تلمسان (محطة لالة سيتي)', 'en': 'Tlemcen (Lalla Setti)'},
    {'ar': 'تيزي وزو (محطة بوخالفة)', 'en': 'Tizi Ouzou (Boukhalfa)'},
    {'ar': 'تمنراست (محطة الأهقار السفرية)', 'en': 'Tamanrasset (Hoggar Station)'},
    {'ar': 'تيارت (محطة الرستميين)', 'en': 'Tiaret (Rustumids Station)'},
    {'ar': 'تيبازة (محطة تيبازة الشاطئ)', 'en': 'Tipaza (Tipaza Beach)'},
    {'ar': 'تندوف (محطة تندوف البرية)', 'en': 'Tindouf (Tindouf Station)'},
  ];

  // بيانات الرحلات التجريبية (كلها تحت إشراف سوجرال إكسبريس حصرياً كطلب المستخدم مع تفاصيل الحافلة والسائق)
  static const List<MockTrip> mockTrips = [
    // رحلات باتنة -> الجزائر العاصمة
    MockTrip(
      id: 'TR-101',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.8,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'الجزائر العاصمة (محطة خروبة البرية)',
      departureTime: '06:00',
      arrivalTime: '11:30',
      duration: '5س و 30د',
      basePrice: 1500,
      dynamicPrice: 1200,
      remainingSeats: 3,
      busType: 'حافلة VIP مكيفة - إنترنت مجاني',
      dealTag: 'خصم الإشغال المبكر 20%',
      busCondition: 'ممتازة (شبه جديدة)',
      hasWifi: true,
      hasTv: true,
      stopsForRest: true,
      driverName: 'عمي أحمد الباتني',
      driverRating: 4.9,
    ),
    MockTrip(
      id: 'TR-102',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.2,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'الجزائر العاصمة (محطة خروبة البرية)',
      departureTime: '13:30',
      arrivalTime: '19:15',
      duration: '5س و 45د',
      basePrice: 1300,
      dynamicPrice: 1300,
      remainingSeats: 14,
      busType: 'حافلة مريحة كلاسيكية',
      dealTag: '',
      busCondition: 'جيدة جداً',
      hasWifi: false,
      hasTv: true,
      stopsForRest: true,
      driverName: 'السائق محمد الطيب',
      driverRating: 4.5,
    ),
    MockTrip(
      id: 'TR-103',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.5,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'الجزائر العاصمة (محطة خروبة البرية)',
      departureTime: '22:00',
      arrivalTime: '03:30',
      duration: '5س و 30د',
      basePrice: 1400,
      dynamicPrice: 1100,
      remainingSeats: 2,
      busType: 'حافلة ليلية VIP درجة أولى',
      dealTag: 'عروض اليوم - المقاعد الأخيرة',
      busCondition: 'ممتازة',
      hasWifi: true,
      hasTv: true,
      stopsForRest: true,
      driverName: 'السائق يزيد جبار',
      driverRating: 4.7,
    ),

    // رحلات باتنة -> قسنطينة
    MockTrip(
      id: 'TR-201',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.0,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'قسنطينة (محطة قدور بلقاسم)',
      departureTime: '07:30',
      arrivalTime: '09:00',
      duration: '1س و 30د',
      basePrice: 400,
      dynamicPrice: 350,
      remainingSeats: 8,
      busType: 'حافلة عادية مريحة',
      dealTag: 'سعر ترويجي صيفي',
      busCondition: 'جيدة',
      hasWifi: false,
      hasTv: false,
      stopsForRest: false,
      driverName: 'صالح بوقرة',
      driverRating: 4.2,
    ),
    MockTrip(
      id: 'TR-202',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.6,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'قسنطينة (محطة قدور بلقاسم)',
      departureTime: '11:00',
      arrivalTime: '12:30',
      duration: '1س و 30د',
      basePrice: 450,
      dynamicPrice: 450,
      remainingSeats: 19,
      busType: 'حافلة مكيفة حديثة',
      dealTag: '',
      busCondition: 'جيدة جداً',
      hasWifi: true,
      hasTv: false,
      stopsForRest: false,
      driverName: 'عبد القادر بن عيسى',
      driverRating: 4.6,
    ),

    // رحلات باتنة -> سطيف
    MockTrip(
      id: 'TR-301',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.3,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'سطيف (المحطة البرية صوالح)',
      departureTime: '08:00',
      arrivalTime: '10:00',
      duration: '2س و 00د',
      basePrice: 600,
      dynamicPrice: 500,
      remainingSeats: 5,
      busType: 'حافلة مكيفة مريحة',
      dealTag: 'عرض الحجز المسبق',
      busCondition: 'جيدة جداً',
      hasWifi: false,
      hasTv: true,
      stopsForRest: true,
      driverName: 'سعيد لعمامرة',
      driverRating: 4.4,
    ),

    // رحلات باتنة -> بسكرة
    MockTrip(
      id: 'TR-401',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.7,
      origin: 'باتنة (محطة مسافرين وسط المدينة)',
      destination: 'بسكرة (محطة الزيبان)',
      departureTime: '09:00',
      arrivalTime: '10:45',
      duration: '1س و 45د',
      basePrice: 500,
      dynamicPrice: 400,
      remainingSeats: 4,
      busType: 'حافلة VIP مكيفة فائقة السرعة',
      dealTag: 'تخفيض الإشغال 20%',
      busCondition: 'ممتازة',
      hasWifi: true,
      hasTv: true,
      stopsForRest: false,
      driverName: 'خالد مكي',
      driverRating: 4.8,
    ),

    // رحلة قسنطينة -> باتنة
    MockTrip(
      id: 'TR-501',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.6,
      origin: 'قسنطينة (محطة قدور بلقاسم)',
      destination: 'باتنة (محطة مسافرين وسط المدينة)',
      departureTime: '15:00',
      arrivalTime: '16:30',
      duration: '1س و 30د',
      basePrice: 450,
      dynamicPrice: 450,
      remainingSeats: 25,
      busType: 'حافلة مكيفة حديثة',
      dealTag: '',
      busCondition: 'جيدة جداً',
      hasWifi: true,
      hasTv: false,
      stopsForRest: false,
      driverName: 'مراد سلطاني',
      driverRating: 4.5,
    ),

    // رحلة الجزائر العاصمة -> باتنة
    MockTrip(
      id: 'TR-601',
      companyName: 'سوجرال إكسبريس (Sogral Express)',
      rating: 4.8,
      origin: 'الجزائر العاصمة (محطة خروبة البرية)',
      destination: 'باتنة (محطة مسافرين وسط المدينة)',
      departureTime: '14:00',
      arrivalTime: '19:30',
      duration: '5س و 30د',
      basePrice: 1500,
      dynamicPrice: 1350,
      remainingSeats: 7,
      busType: 'حافلة VIP مكيفة - إنترنت مجاني',
      dealTag: 'حجز مقاعد العائلات متوفر',
      busCondition: 'ممتازة',
      hasWifi: true,
      hasTv: true,
      stopsForRest: true,
      driverName: 'عمي جعفر الخروبي',
      driverRating: 4.9,
    ),
  ];
}
