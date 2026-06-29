# وثيقة متطلبات النظام (SRS)
## المنصة الوطنية لحجز وتتبع النقل البري — الجزائر

### Software Requirements Specification (SRS)
### National Land Transport Booking & Tracking Platform — Algeria

**الإصدار / Version:** 1.0
**التاريخ / Date:** 28 يونيو 2026 — June 28, 2026
**النطاق / Scope:** متطلبات وظيفية ومبتكرة فقط — لا يشمل البنية التقنية / Functional & innovation requirements only — excludes technical architecture

---

## 1. نظرة عامة على المشروع | Project Overview

### 1.1 الرؤية | Vision

**عربي:**
ليست المنصة مجرد تطبيق لحجز تذاكر الحافلات، بل هي **السجل الرسمي الموحّد للنقل البري في الجزائر** — منظومة رقمية تربط وزارة النقل، مديريات النقل الولائية، شركات النقل العمومية والخاصة، السائقين، والمسافرين، في منصة واحدة موثوقة وقابلة للتتبع.

**English:**
This platform is not merely a bus-ticket booking app, but the **official unified registry for land transport in Algeria** — a digital ecosystem connecting the Ministry of Transport, provincial transport directorates, public and private transport companies, drivers, and travelers in a single trusted, traceable system.

### 1.2 ما يميز المنصة | What Sets This Platform Apart

| الميزة / Feature | الوصف بالعربية | English Description |
|---|---|---|
| تذكرة QR ذكية | تذكرة لا يمكن تزويرها، تُفحص فوريًا، وتُغلق آليًا بعد الاستخدام | Tamper-resistant ticket, scanned instantly, auto-invalidated after use |
| تتبع مباشر | موقع الحافلة لحظيًا على الخريطة مع وقت وصول متوقع دقيق | Live bus location on map with accurate ETA |
| تسعير ذكي تلقائي | تعديل السعر آليًا حسب الإشغال والوقت المتبقي للرحلة | Automatic price adjustment based on occupancy and time-to-departure |
| مساعد ذكي (AI) | يجيب، يقترح، يترجم، ويتوقع التأخير | Answers, suggests, translates, and predicts delays |
| التحقق والثقة | تصنيف الشركات والسائقين بناءً على الالتزام والسلامة | Company/driver scoring based on punctuality and safety |
| الشمولية | دعم عربي / فرنسي / أمازيغي، ونمط بيانات منخفضة | Arabic/French/Amazigh support, low-data mode |

---

## 2. الفاعلون في النظام | System Actors

1. **المسافر (Traveler)**
2. **السائق (Driver)**
3. **الشركة / صاحب الحافلة (Company / Bus Owner)**
4. **الوزارة / الجهة الرقابية (Ministry / Regulator)**
5. **النظام الذكي (AI Layer)** — طبقة أفقية تخدم جميع الفاعلين / horizontal layer serving all actors

---

## 3. متطلبات المسافر | Traveler Requirements

### 3.1 البحث والحجز | Search & Booking

**عربي:**
- البحث عن الرحلات حسب الوجهة، التاريخ، والوقت.
- عرض المقاعد المتاحة بمخطط تفاعلي للحافلة (اختيار المقعد بصريًا).
- الحجز الفردي والجماعي (حجز عدة مقاعد متجاورة للعائلة/المجموعة دفعة واحدة).
- قائمة انتظار آلية عند اكتمال الرحلة، مع إشعار فوري عند توفر مقعد.
- الدفع الإلكتروني المتعدد (بطاقة، محفظة رقمية) + **خيار الدفع النقدي عند الانطلاق** كبديل، لضمان الشمولية في السياق الجزائري.
- حفظ "المحطات المفضلة" والرحلات المتكررة لتسريع الحجوزات القادمة.

**English:**
- Search trips by destination, date, and time.
- Visual interactive seat map for selection.
- Individual and group booking (reserve multiple adjacent seats in one transaction).
- Automatic waitlist when a trip is full, with instant notification when a seat opens.
- Multiple electronic payment options (card, e-wallet) **plus a cash-on-departure option**, ensuring inclusivity given Algeria's payment landscape.
- Saved "favorite stops" and recurring trips to speed up future bookings.

### 3.2 التذكرة الذكية (QR) | Smart QR Ticket — *الميزة المحورية | Core Innovation*

**عربي:**
- تُصدر فور تأكيد الدفع كرمز QR فريد ومشفّر، غير قابل للتزوير أو الاستخدام المتكرر.
- تتضمن: اسم الراكب، رقم الرحلة، المقعد، نقطة الصعود، وصلاحية زمنية محددة.
- تعمل **بدون اتصال بالإنترنت** عند الفحص (تخزين محلي مؤقت على جهاز السائق) لضمان عملها في المناطق ضعيفة التغطية.
- تتحول تلقائيًا إلى "مستخدمة" بعد الفحص الأول، مما يمنع مشاركتها أو إعادة استخدامها.
- إشعار فوري للمسافر بمجرد فحص تذكرته (تأكيد الصعود الفعلي للحافلة).
- إمكانية تحويل التذكرة لشخص آخر (هبة/بيع) من داخل التطبيق مع تحديث الاسم المرتبط بها رسميًا.

**English:**
- Issued immediately upon payment confirmation as a unique, encrypted, non-forgeable QR code.
- Encodes: passenger name, trip ID, seat, boarding point, and a defined validity window.
- Functions **offline at scan time** (temporary local cache on the driver's device) to remain reliable in low-connectivity areas.
- Automatically flips to "used" status after the first scan, preventing sharing or reuse.
- Instant push notification to the traveler the moment their ticket is scanned (real boarding confirmation).
- In-app ticket transfer (gift/resale) to another person, with the bound name officially updated.

### 3.3 التتبع المباشر | Live Tracking

**عربي:**
- موقع الحافلة لحظيًا على الخريطة طوال الرحلة.
- وقت وصول متوقع (ETA) يُعاد حسابه تلقائيًا حسب الأشغال والازدحام والأحوال الجوية.
- إشعارات فورية: تأخير، تغيير رصيف الانطلاق، إلغاء الرحلة، اقتراب الحافلة من نقطة الصعود.
- مشاركة موقع الرحلة مباشرة مع أحد أفراد العائلة (رابط تتبع مؤقت دون الحاجة لتثبيت التطبيق).
- زر طوارئ داخل التطبيق أثناء الرحلة يصل مباشرة بخدمات الطوارئ وبالشركة المشغّلة.

**English:**
- Real-time bus location on the map throughout the trip.
- ETA automatically recalculated based on roadworks, congestion, and weather.
- Instant alerts: delays, platform changes, trip cancellation, bus approaching the boarding point.
- Live trip-location sharing with a family member via a temporary link (no app installation required on their end).
- In-app emergency button during the trip, connecting directly to emergency services and the operating company.

### 3.4 الثقة والتقييم | Trust & Rating

**عربي:**
- تقييم السائق، الحافلة، والشركة بعد كل رحلة.
- عرض "تصنيف الموثوقية" لكل شركة (احترام التوقيت، الأمان، النظافة) قبل الحجز.
- سجل علني (مبسّط) لمعدل التأخير التاريخي لكل خط/شركة.

**English:**
- Rate driver, bus, and company after each trip.
- A visible "trust score" per company (punctuality, safety, cleanliness) shown before booking.
- A simplified public record of historical delay rates per route/company.

### 3.5 الشمولية والوصول | Accessibility & Inclusion

**عربي:**
- دعم اللغات: العربية، الفرنسية، الأمازيغية (والإنجليزية لاحقًا).
- وضع "بيانات منخفضة" — نسخة خفيفة من التطبيق للمناطق ضعيفة التغطية (الجنوب والمناطق الجبلية).
- دعم القراءة الصوتية (نص-إلى-كلام) لذوي الإعاقة البصرية.
- بطاقات مخفّضة: طلبة، كبار السن، ذوو الاحتياجات الخاصة.

**English:**
- Language support: Arabic, French, Amazigh (English planned later).
- "Low-data mode" — a lightweight app version for poor-coverage regions (southern and mountainous areas).
- Text-to-speech support for visually impaired users.
- Discounted profiles: students, seniors, people with special needs.

---

## 4. متطلبات السائق | Driver Requirements

**عربي:**
- تطبيق مستقل وخفيف مخصص للسائق.
- فحص تذكرة QR بكاميرا الهاتف، مع نتيجة فورية (صالحة / مستخدمة / مرفوضة) وصوت/لون تأكيد واضح.
- عرض قائمة الركاب المتوقع صعودهم في كل محطة، بالاسم والمقعد.
- بدء وإنهاء الرحلة بضغطة واحدة (يُفعّل التتبع المباشر للمسافرين تلقائيًا).
- إبلاغ سريع عن عطل، تأخير، أو حادث — يُرسل تلقائيًا للشركة وللوزارة إذا تجاوز حدًا معينًا من الخطورة.
- ملاحة مدمجة مع تنبيهات الطريق (حالة الطريق، إغلاقات، أحوال جوية).

**English:**
- A standalone, lightweight driver-only application.
- Scan QR tickets via phone camera, with instant result (valid / used / rejected) and clear sound/color confirmation.
- View the list of passengers expected to board at each stop, by name and seat.
- One-tap trip start/end (automatically activates live tracking for travelers).
- Quick incident reporting (breakdown, delay, accident) — auto-escalated to the company and the Ministry if severity crosses a defined threshold.
- Built-in navigation with road alerts (road status, closures, weather).

---

## 5. متطلبات الشركة / صاحب الحافلة | Company / Bus Owner Requirements

**عربي:**
- إدارة الأسطول: الحافلات، السائقين، خطوط السير.
- إنشاء الرحلات وتحديد الأسعار وعدد المقاعد.
- لوحة تتبع مباشرة لكل الحافلات النشطة في الأسطول.
- تقارير الإيرادات ونسب الإشغال لكل خط ولكل رحلة.
- استقبال تنبيهات الصيانة الدورية المرتبطة بكل حافلة.
- الوصول إلى تصنيف "الموثوقية" الخاص بالشركة لفهم نقاط التحسين.

**English:**
- Fleet management: buses, drivers, routes.
- Create trips, set prices, define seat capacity.
- Live tracking dashboard for all active buses in the fleet.
- Revenue and occupancy reports per route and per trip.
- Scheduled maintenance alerts tied to each bus.
- Access to the company's own "trust score" to identify areas for improvement.

---

## 6. متطلبات الوزارة / الجهة الرقابية | Ministry / Regulator Requirements

**عربي:**
- لوحة تحكم وطنية تعرض جميع الرحلات، الشركات، والحافلات النشطة في الوقت الحقيقي.
- إحصائيات شاملة: نسب التأخير، كثافة النقل حسب الخط والولاية، الشكاوى.
- مراقبة احترام التوقيت والسلامة لكل شركة ومركبة.
- إصدار تقارير دورية قابلة للتصدير لدعم التخطيط الوطني للنقل.
- لوحة "تحليل الطلب" تُظهر الخطوط ذات الطلب غير المُلبّى لدعم قرارات التوسع المستقبلي.

**English:**
- A national dashboard showing all trips, companies, and active buses in real time.
- Comprehensive statistics: delay rates, transport density by route/province, complaints.
- Punctuality and safety monitoring per company and per vehicle.
- Periodic, exportable reports supporting national transport planning.
- A "demand analysis" view highlighting underserved routes to inform future expansion decisions.

---

## 7. التسعير الذكي | Smart Dynamic Pricing

**عربي:**
يعمل النظام تلقائيًا على مراقبة نسبة الإشغال القريبة من وقت الانطلاق:
- إذا تبقّت نسبة معينة من المقاعد فارغة قبل ساعة أو ساعتين من الانطلاق، يخفّض النظام السعر تلقائيًا.
- يُرسل إشعارًا فوريًا للمستخدمين المهتمين بهذا الخط.
- تُعرض هذه الرحلات في قسم خاص: "عروض اليوم".
- يمكن للشركة تحديد الحد الأدنى للسعر المسموح به، حتى لا يقل الخصم عن عتبة مقبولة من الربحية.

**English:**
The system automatically monitors occupancy as departure approaches:
- If a defined percentage of seats remains empty one or two hours before departure, price is automatically reduced.
- Interested users receive an instant notification about that route.
- These trips appear in a dedicated "Today's Deals" section.
- Companies can set a minimum price floor to protect profitability.

---

## 8. المساعد الذكي (AI) | AI Assistant

**عربي:**
- اقتراح أقرب رحلة أو أفضل سعر حسب طلب المستخدم بلغة طبيعية.
- توقع احتمالية التأخير بناءً على بيانات تاريخية وحالة الطريق الحالية.
- اقتراح رحلة بديلة عند الإلغاء أو الامتلاء.
- الإجابة على استفسارات المستخدمين (سياسة الاسترجاع، المرافق المتاحة، إلخ).
- ترجمة فورية بين العربية والفرنسية والأمازيغية داخل واجهة الدعم.

**English:**
- Suggests the nearest trip or best price from natural-language requests.
- Predicts delay probability based on historical data and current road conditions.
- Suggests an alternative trip when one is cancelled or full.
- Answers user questions (refund policy, available amenities, etc.).
- Real-time translation between Arabic, French, and Amazigh within the support interface.

---

## 9. ميزات إضافية مقترحة | Additional Proposed Features

| الميزة | الوصف | Feature | Description |
|---|---|---|---|
| تتبع الأمتعة | رمز منفصل لكل قطعة أمتعة مسجّلة | Luggage tracking | Separate tag/code per checked bag |
| الإبلاغ عن مفقودات | نموذج داخل التطبيق مرتبط برقم الرحلة | Lost & found | In-app form linked to trip ID |
| برنامج نقاط ومكافآت | نقاط عن كل رحلة، قابلة للاستبدال | Loyalty points | Earned per trip, redeemable |
| رفيق الرحلة (اختياري) | ربط راكبين متكررين على نفس الخط | Trip companion (opt-in) | Connect repeat travelers on same route |
| نقطة توقف ذكية | اقتراح محطة وسطية حسب تجمّع طلبات الركاب | Smart stop suggestion | Mid-route stop suggested from clustered demand |

---

## 10. ملاحظات ختامية | Closing Notes

**عربي:**
هذا المستند يغطي الجانب الوظيفي والابتكاري للمنصة فقط، بما يتوافق مع طلب التركيز على الميزات المبتكرة (QR، التتبع، التحقق، التسعير الذكي، الذكاء الاصطناعي). الجانب التقني (الأنظمة، قواعد البيانات، البنية البرمجية) مُستثنى عمدًا من هذا الإصدار، وسيُتناول في وثيقة منفصلة عند الحاجة.

**English:**
This document deliberately covers only the functional and innovation-focused aspects of the platform (QR ticketing, tracking, verification, smart pricing, AI), per the requested scope. Technical architecture (systems, databases, software stack) is intentionally excluded from this version and will be addressed in a separate document if needed.
