import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:masaratech/core/theme/app_theme.dart';
import 'package:masaratech/features/search_map/data/mock_search_data.dart';
import 'package:masaratech/features/search_map/presentation/screens/payment_screen.dart';

enum AIState {
  welcome,
  searchOrigin,
  searchDest,
  searchConfirm,
  delayPrediction,
  weatherStatus
}

class AIAssistantSheet extends StatefulWidget {
  const AIAssistantSheet({super.key});

  @override
  State<AIAssistantSheet> createState() => _AIAssistantSheetState();
}

class _AIAssistantSheetState extends State<AIAssistantSheet> {
  AIState _aiState = AIState.welcome;
  bool _isThinking = false;

  // خيارات البحث المختارة برمجياً عبر المساعد
  String _selectedOrigin = '';
  String _selectedDestination = '';

  // تغيير حالة المساعد مع محاكاة تأثير "التفكير" للذكاء الاصطناعي لجمالية الواجهة
  void _changeState(AIState newState) {
    setState(() {
      _isThinking = true;
    });

    Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _aiState = newState;
          _isThinking = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. شريط الإغلاق العلوي والمقبض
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
          const SizedBox(height: 14),

          // 2. رأس المساعد الذكي
          Row(
            children: [
              // أيقونة المساعد الروبوتية النابضة
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.oceanMist.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppTheme.oceanMist,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المساعد الذكي للرحلات',
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Text(
                      'مساراتك AI • متصل وجاهز لمساعدتك',
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 10,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.textSecondaryColor, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 20),

          // 3. القسم العلوي الديناميكي المتغير (Dynamic Context Widget)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 140),
            child: _isThinking
                ? _buildThinkingWidget()
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildDynamicContext(),
                  ),
          ),
          const SizedBox(height: 24),

          // 4. القسم السفلي لرقاقات الاختيار التفاعلية (Action Prompt Chips)
          _isThinking ? const SizedBox(height: 50) : _buildBottomOptions(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // تأثير التفكير الخاص بالمساعد
  Widget _buildThinkingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.oceanMist,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'مساراتك AI يحلل البيانات...',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 11,
              color: AppTheme.textSecondaryColor,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // بناء الودجت العلوية الديناميكية بناءً على حالة المساعد
  Widget _buildDynamicContext() {
    switch (_aiState) {
      case AIState.welcome:
        return _buildSpeechBubble(
          text: 'أهلاً بك ياسين! أنا مساعدك الذكي لنظام النقل البري في الجزائر. يمكنني مساعدتك في البحث الفوري عن الحافلات وحجزها، معرفة احتمالية تأخر المواعيد، أو التحقق من طقس طريق السفر. اختر ما تود القيام به بالأسفل!',
          child: const SizedBox.shrink(),
        );

      case AIState.searchOrigin:
        return _buildSpeechBubble(
          text: 'حسناً، لنبدأ بالبحث عن رحلتك. هل تود تحديد موقعك الحالي للانطلاق منه؟ أو يمكنك تحديد ولاية الانطلاق يدوياً بالأسفل:',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location, color: AppTheme.primaryColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'موقعك الحالي المقترح: باتنة (وسط المدينة)',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        );

      case AIState.searchDest:
        return _buildSpeechBubble(
          text: 'ممتاز، ولاية الانطلاق هي [$_selectedOrigin]. الآن، حدد ولاية الوصول المقصودة بالأسفل:',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.oceanMist.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'مسار البحث: $_selectedOrigin - جاري تحديد محطة الوصول...',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.oceanMist,
              ),
            ),
          ),
        );

      case AIState.searchConfirm:
        // رحلة محاكاة مطابقة للخيارات
        return _buildSpeechBubble(
          text: 'رائع! لقد عثرت على رحلة شاغرة ومثالية تابعة لمؤسسة "سوجرال إكسبريس". هل تود تأكيد الحجز والذهاب مباشرة لصفحة الدفع الآمن؟',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryColor.withAlpha(40)),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'سوجرال إكسبريس (حافلة VIP)',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                    ),
                    Text(
                      '1200 د.ج',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.oceanMist),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.directions_bus, size: 14, color: AppTheme.secondaryColor),
                    const SizedBox(width: 6),
                    Text(
                      '$_selectedOrigin - $_selectedDestination',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المغادرة: 13:30 • الوصول: 19:00',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: AppTheme.textSecondaryColor),
                    ),
                    Text(
                      'المدة: 5س و 30د',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: AppTheme.textSecondaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

      case AIState.delayPrediction:
        return _buildSpeechBubble(
          text: 'تم تحليل الخط التاريخي ومؤشرات السير لرحلة [باتنة - الجزائر]. إليك توقع المساعد الذكي لمستوى الانتظام والتأخر:',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FBFD),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'احتمالية التأخر المتوقع',
                      style: GoogleFonts.ibmPlexSansArabic(fontSize: 11, color: AppTheme.textPrimaryColor),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        'منخفضة 🟢 12%',
                        style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  value: 0.12,
                  color: Colors.green,
                  backgroundColor: AppTheme.alabasterGrey,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'ملاحظة AI: خط السير سالك تماماً، تأخر طفيف متوقع بمدخل البويرة بسبب أعمال الصيانة الجارية.',
                    style: GoogleFonts.ibmPlexSansArabic(fontSize: 9, color: AppTheme.textSecondaryColor),
                  ),
                ),
              ],
            ),
          ),
        );

      case AIState.weatherStatus:
        return _buildSpeechBubble(
          text: 'إليك تقرير الطقس الذكي المحدث على طول الطريق السيار والولايات المعنية بسفرك:',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50.withAlpha(90),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.wb_sunny_rounded, color: Colors.amber.shade700, size: 36),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طقس الطريق السيار (شرق-غرب)',
                        style: GoogleFonts.ibmPlexSansArabic(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'صافي ومشمس • درجة الحرارة 28°م\nسرعة الرياح ملائمة للسفر (14 كم/س الرؤية ممتازة).',
                        style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: AppTheme.textSecondaryColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }

  // ويدجت فقاعة كلام المساعد المريحة
  Widget _buildSpeechBubble({required String text, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppTheme.alabasterGrey.withAlpha(120),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 12.5,
              height: 1.5,
              color: AppTheme.textPrimaryColor,
            ),
          ),
          child,
        ],
      ),
    );
  }

  // بناء رقاقات الخيارات التفاعلية السفلية (Prompt Options)
  Widget _buildBottomOptions() {
    switch (_aiState) {
      case AIState.welcome:
        return Column(
          children: [
            _buildOptionButton(
              label: '🔍 أبحث عن رحلة وحجزها فوراً',
              onTap: () => _changeState(AIState.searchOrigin),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildOptionButton(
                    label: '⏱️ احتمالية التأخر',
                    onTap: () => _changeState(AIState.delayPrediction),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildOptionButton(
                    label: '☀️ طقس طريق السفر',
                    onTap: () => _changeState(AIState.weatherStatus),
                  ),
                ),
              ],
            ),
          ],
        );

      case AIState.searchOrigin:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // موقع مقترح سريع
            _buildOptionButton(
              label: '📍 انطلق من موقعي الحالي المقترح (باتنة)',
              onTap: () {
                setState(() {
                  _selectedOrigin = 'باتنة (محطة مسافرين وسط المدينة)';
                });
                _changeState(AIState.searchDest);
              },
              isHighlight: true,
            ),
            const SizedBox(height: 10),
            Text(
              'أو اختر مدينة أخرى:',
              style: GoogleFonts.ibmPlexSansArabic(fontSize: 10, color: AppTheme.textSecondaryColor),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['باتنة', 'الجزائر العاصمة', 'سطيف', 'قسنطينة'].map((city) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ActionChip(
                      label: Text(city),
                      labelStyle: GoogleFonts.ibmPlexSansArabic(fontSize: 11, color: AppTheme.primaryColor),
                      onPressed: () {
                        setState(() {
                          _selectedOrigin = city;
                        });
                        _changeState(AIState.searchDest);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            _buildCancelButton(),
          ],
        );

      case AIState.searchDest:
        final destinations = _selectedOrigin.contains('باتنة')
            ? ['الجزائر العاصمة', 'بسكرة', 'سطيف']
            : ['باتنة', 'بسكرة', 'قسنطينة'];
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: destinations.map((city) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: ActionChip(
                      label: Text(city),
                      labelStyle: GoogleFonts.ibmPlexSansArabic(fontSize: 11, color: AppTheme.primaryColor),
                      onPressed: () {
                        setState(() {
                          _selectedDestination = city;
                        });
                        _changeState(AIState.searchConfirm);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            _buildCancelButton(),
          ],
        );

      case AIState.searchConfirm:
        return Column(
          children: [
            ElevatedButton(
              onPressed: () {
                // إغلاق المساعد والانتقال الفوري لشاشة الدفع بالرحلة المحاكة
                Navigator.pop(context);
                final simulatedTrip = MockTrip(
                  id: 'TR-AI-909',
                  companyName: 'سوجرال إكسبريس (Sogral Express)',
                  rating: 4.8,
                  origin: _selectedOrigin,
                  destination: _selectedDestination,
                  departureTime: '13:30',
                  arrivalTime: '19:00',
                  duration: '5س و 30د',
                  basePrice: 1200.0,
                  dynamicPrice: 1200.0,
                  remainingSeats: 18,
                  busType: 'حافلة VIP مكيفة - إنترنت مجاني',
                  dealTag: 'حجز ذكي عبر المساعد AI',
                  busCondition: 'ممتازة (شبه جديدة)',
                  hasWifi: true,
                  hasTv: true,
                  stopsForRest: true,
                  driverName: 'عمي أحمد الباتني',
                  driverRating: 4.9,
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentScreen(
                      trip: simulatedTrip,
                      tripDate: DateTime.now(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.oceanMist,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.payment, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'تأكيد الحجز والذهاب للدفع',
                    style: GoogleFonts.ibmPlexSansArabic(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildCancelButton(label: 'البدء من جديد للبحث'),
          ],
        );

      case AIState.delayPrediction:
      case AIState.weatherStatus:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => _changeState(AIState.welcome),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'العودة للمساعد',
                  style: GoogleFonts.ibmPlexSansArabic(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'إغلاق المساعد',
                  style: GoogleFonts.ibmPlexSansArabic(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
    }
  }

  // بناء أزرار الخيارات التفاعلية
  Widget _buildOptionButton({required String label, required VoidCallback onTap, bool isHighlight = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isHighlight ? AppTheme.oceanMist : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isHighlight ? AppTheme.oceanMist : AppTheme.primaryColor.withAlpha(40)),
          boxShadow: [
            if (isHighlight)
              BoxShadow(
                color: AppTheme.oceanMist.withAlpha(80),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            else
              const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1.5)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isHighlight ? Colors.white : AppTheme.primaryColor,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: isHighlight ? Colors.white : AppTheme.primaryColor.withAlpha(150),
            ),
          ],
        ),
      ),
    );
  }

  // زر الإلغاء للبحث
  Widget _buildCancelButton({String label = 'إلغاء البحث'}) {
    return TextButton(
      onPressed: () => _changeState(AIState.welcome),
      child: Text(
        label,
        style: GoogleFonts.ibmPlexSansArabic(
          color: Colors.redAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
