# مواصفات التصميم — واجهة المستخدم (UI Design Spec)
## منصة حجز وتتبع النقل البري | Land Transport Booking Platform

**النوع:** مرجع تصميم وظيفي (Layout & Widgets only) — بدون تحديد ألوان
**Type:** Functional design reference (layout & widgets only) — color-agnostic

> ملاحظة: الألوان متروكة بالكامل لمرحلة تصميم الهوية البصرية (Branding). هذا الملف يصف فقط البنية، التراتبية، ونوع كل عنصر (Widget).
> Note: Colors are deferred entirely to the branding phase. This file describes only structure, hierarchy, and widget type for each element.

---

## 0. مبدأ التصميم العام | General Design Principle

**عربي:** نمط بصري نظيف (Soft UI / Neumorphic-lite) مبني على بطاقات بزوايا دائرية كبيرة (large rounded corners)، تباعد توليدي واسع (generous white space)، وتدرّج بصري واضح بين عنصر أساسي واحد بارز في كل شاشة وعناصر ثانوية مسطحة. لا حواف حادة، لا فواصل خطية ثقيلة — التجميع يتم عبر البطاقات (cards) والظل الخفيف (soft shadow) فقط.

**English:** Clean soft-UI visual language built on cards with large rounded corners, generous white space, and a clear visual hierarchy with exactly one bold "hero" element per screen and otherwise flat secondary elements. No hard edges, no heavy divider lines — grouping is achieved through cards and soft shadows only.

---

## 1. الشاشة الأولى — البحث والخريطة | Screen 1: Search & Map

### 1.1 البنية العامة | Layout Structure
ترتيب عمودي من ثلاث طبقات (Vertical 3-zone stack):

1. **منطقة الخريطة (Map Zone)** — الثلث العلوي، بطاقة واحدة كبيرة بزوايا سفلية دائرية فقط (flows into next zone).
2. **بطاقة الإجراء العائمة (Floating Action Card)** — بطاقة بيضاء/فاتحة تتراكب جزئيًا فوق حافة الخريطة السفلية (overlapping card), زوايا دائرية كاملة من جميع الجهات، ظل ناعم واضح يفصلها عن الخلفية.
3. **زر الإجراء الرئيسي (Primary CTA)** — أسفل البطاقة، ملاصق لحافتها السفلية.

### 1.2 مكونات منطقة الخريطة | Map Zone Widgets

| العنصر | النوع (Widget Type) | الوصف |
|---|---|---|
| حقل البحث العائم | `Floating Search Bar` | شريط بيضاوي عائم فوق الخريطة، أيقونة بحث (lens) يسار، أيقونة GPS/تحديد موقع دائرية يمين |
| دبوس الانطلاق | `Map Pin — Origin` | دبوس دائري بنقطة مركزية مملوءة |
| دبوس الوجهة | `Map Pin — Destination` | دبوس بنفس الشكل، متمايز بشكل/حجم بسيط فقط لا بالألوان |
| خط المسار | `Route Polyline` | خط متعرّج يربط الدبوسين، نمط متقطع أو منحني (لا يتبع الشارع حرفيًا في هذا المستوى من التصميم) |
| زر "فتح الخريطة" | `Pill Button (secondary, floating bottom-right of map)` | كبسولة صغيرة بأيقونة + نص، تطفو عند الحافة السفلية لمنطقة الخريطة |

### 1.3 مكونات البطاقة العائمة | Floating Card Widgets

- **عنوان توجيهي (Prompt Heading)**: نص بسطرين، جزء منه بخط عادي وجزء (كلمة مفتاحية) بخط Bold — `Mixed-weight Heading`.
- **حقل "من" (Origin Input)**: `Inline Input Row` — نقطة دائرية صغيرة (bullet) + نص + خط فاصل عمودي خفيف ينزل للحقل التالي.
- **حقل "إلى" (Destination Input)**: نفس النوع، بنقطة مربعة أو شكل مختلف بسيط للتمييز عن "من".
- **زر الإدخال الصوتي**: `Circular Icon Button (elevated, overlapping the two input rows)` — دائرة بارزة بظل واضح، تتراكب بصريًا بين الحقلين، أيقونة مايكروفون.
- **محدد التاريخ**: `Chip / Tag Selector` — كبسولة صغيرة بأيقونة تقويم + نص ("اليوم"/Today).
- **محدد عدد الركاب**: `Chip / Tag Selector` — نفس النوع، نص فقط بدون أيقونة بارزة.
- **زر البحث الرئيسي**: `Full-width Primary Button` — مستطيل كامل العرض بزوايا دائرية كبيرة، خلفية معتمة (dark fill)، نص أبيض مركزي.

---

## 2. الشاشة الثانية — قائمة نتائج الرحلات | Screen 2: Trip Results List

### 2.1 البنية العامة | Layout Structure

ترتيب عمودي من أربع طبقات:

1. **شريط رأس الصفحة (Header Bar)** — زر رجوع يسار، أيقونة ثانوية (مفضّلة/مشاركة) يمين، بلا عنوان مركزي ظاهر إلزاميًا.
2. **محدد نوع النقل (Transport Type Selector)** — شريط أفقي من أيقونات دائرية.
3. **شريط المرشّحات (Filter Chips Row)** — شريط أفقي قابل للتمرير من كبسولات صغيرة.
4. **قائمة بطاقات الرحلات (Scrollable Trip Cards List)** — العنصر الرئيسي والأكبر في الشاشة.

### 2.2 محدد نوع النقل | Transport Type Selector

- `Segmented Icon Group` — مجموعة من 4 عناصر متجاورة بمسافات متساوية:
  - كل عنصر = `Icon inside Rounded Square/Circle` + تسمية نصية أسفل الأيقونة.
  - العنصر المُحدَّد (selected state) يتميّز بخلفية مملوءة بارزة (filled background)، بينما الباقي بخلفية شفافة أو محايدة خفيفة (outline/ghost state).
  - أول عنصر بدون تسمية ("الكل/All") يُعرض كأيقونة شبكة (grid icon) فقط.

### 2.3 شريط المرشّحات | Filter Chips

- `Pill Chip` × عدد المرشّحات — كبسولة بأيقونة صغيرة + نص (مثال: "سعر خاص"، "بتذاكر فقط").
- كل Chip مستقل بصريًا (لا حدود مشتركة)، قابل للنقر/التفعيل الفردي.

### 2.4 بطاقة الرحلة (العنصر الأهم في الشاشة) | Trip Card — Core Repeating Component

هذا هو الـ Widget الأكثر أهمية في كل القائمة، ويتكرر لكل رحلة. بنيته الداخلية:

```
┌─────────────────────────────────────────┐
│  [خط زمني عمودي صغير]   [نص تفاصيل]    [Badge السعر]  │
│   ●  11:00  Home                          ┌────────┐ │
│   |                                       │ $ 7.3  │ │
│   ○  11:35  Airport                       └────────┘ │
│  ───────────────────────────────────────────────────  │
│  [أيقونة مسافة] 12km     [أيقونة وقت] Travel 35 min   │
└─────────────────────────────────────────┘
```

**تفصيل العناصر الفرعية:**

| العنصر | النوع | الوصف |
|---|---|---|
| الخط الزمني العمودي | `Vertical Timeline Indicator` | نقطة مملوءة (نقطة الانطلاق) متصلة بخط عمودي قصير بنقطة مفرّغة (الوجهة) |
| وقت الانطلاق/الوجهة | `Time + Location Label Pair` | نص الوقت Bold، نص المكان Regular أسفله مباشرة |
| شارة السعر | `Price Badge (top-right corner)` | شكل بيضاوي/كبسولة مرتفعة بزاوية البطاقة العلوية، تباين عالٍ عن خلفية البطاقة (يبرز كعنصر قابل للنقر وإن لم يكن كذلك دائمًا) |
| الفاصل الداخلي | `Soft Divider` | خط رفيع جدًا فاتح يفصل قسم التوقيت عن قسم المعلومات الإضافية أسفل البطاقة |
| صف المعلومات السفلي | `Icon + Label Row (horizontal, 2 items)` | أيقونة صغيرة (مسافة/مسار) + نص، وأيقونة (ساعة) + نص "مدة الرحلة" — بمسافة فاصلة بينهما |

**ملاحظة تصميمية مهمة:** بطاقة الرحلة الواحدة لا تحتوي على إطار/حد ظاهر بل تعتمد بالكامل على خلفية البطاقة الموحدة + ظل خفيف جدًا للفصل عن البطاقات المجاورة (`flat card on neutral surface`, لا `bordered card`).

---

## 3. الشاشة الثالثة — التذكرة الرقمية | Screen 3: Digital Ticket

هذه الشاشة هي الأهم من الناحية الوظيفية (مرتبطة مباشرة بميزة QR/Barcode في SRS). بنيتها مقسّمة لثلاث مناطق رأسية واضحة:

### 3.1 شريط الرأس | Header Bar
- زر رجوع يسار (دائري، أيقونة سهم).
- أيقونة ثانوية يمين (مشاركة/مفضّلة).

### 3.2 بطاقة التذكرة الرئيسية | Main Ticket Card — *العنصر المحوري*

بطاقة واحدة موحّدة بزوايا دائرية كبيرة جدًا، مقسّمة داخليًا إلى ثلاث طبقات فرعية متراصة بدون فجوات (single card, internally segmented):

**الطبقة الفرعية 1 — شريط رقم التذكرة (Ticket ID Strip)**
- `Header Strip` بخلفية مميزة (لون مختلف عن باقي البطاقة، لكن دون تحديد اللون نفسه هنا) تمتد بعرض البطاقة الكامل، بزوايا دائرية فقط في الأعلى.
- يحتوي نص رقم التذكرة/الرحلة مركزيًا، خط Bold كبير.

**الطبقة الفرعية 2 — منطقة تفاصيل الرحلة (Trip Detail Zone)**
مكوّن مركزي مهم يُعاد استخدامه أيضًا كمفهوم تصميم في أي مكان آخر يحتاج "ملخص رحلة":

```
11:00 ──────●═══════════○────── 11:35
Home                          Airport
```

- `Dual Time Header` — وقتان كبيران (Bold) في طرفي الصف، يمثلان الانطلاق والوصول.
- `Progress Line Connector` — خط أفقي يربط بين الوقتين، بنقطة مملوءة في البداية ونقطة مفرّغة في النهاية (نفس منطق الخط الزمني العمودي في الشاشة 2 لكن بشكل أفقي هنا).
- أسفل كل وقت: اسم المكان (Home / Airport) بخط Regular أصغر.

تحتها، صف معلومات ثنائي العمود:
- **العمود الأيسر**: `Label + Value Stack` — "Date" فوق القيمة "12 Oct 2020".
- **العمود الأيمن**: `Status Pill` — كبسولة صغيرة بارزة تحتوي رقم المقعد ("Seat 43").

تحتها، صف بيانات الراكب:
- **Label + Value Row**: "Passenger" فوق الاسم الكامل، مع أيقونة دائرية صغيرة (`Circular Icon Button — add companion`) بمحاذاة يمين الصف لإضافة راكب إضافي.
- **Label + Value Row** مماثل لـ "ID"، مع أيقونة تعديل (`Circular Icon Button — edit`) بنفس المحاذاة.

**الطبقة الفرعية 3 — منطقة الباركود/QR (Scan Zone)**
- فاصل متقطع أفقي (`Perforated/Dashed Divider`) يحاكي بصريًا "تذكرة قابلة للتمزيق" — هذا عنصر تصميمي مهم يجب الحفاظ عليه لأنه يعطي إحساس "تذكرة حقيقية".
- `Barcode / QR Visual` بعرض كامل تقريبًا، مركزي.
- رقم تسلسلي نصي أسفل الباركود مباشرة (نسخة قابلة للقراءة البشرية من نفس الكود).
- صف أيقونات سفلي صغير: `Icon Button — Download` (يسار) و `Icon Button — Info/Help` (يمين)، متباعدان بأقصى الإمكان داخل نفس الصف.

### 3.3 زر الحفظ الرئيسي | Primary Save Button
- `Full-width Primary Button` خارج البطاقة، أسفل الشاشة — نفس نوع الزر المستخدم في الشاشة الأولى ("Search") لضمان اتساق نظام الأزرار الأساسية عبر التطبيق.

---

## 4. مكتبة المكوّنات الموحّدة | Unified Component Library

ملخص لكل أنواع الـ Widgets المستخدمة عبر الشاشات الثلاث، لإعادة استخدامها كنظام تصميم (Design System) موحّد:

| المكوّن | الاستخدام | يظهر في الشاشات |
|---|---|---|
| `Floating Search Bar` | بحث عن موقع | 1 |
| `Circular Icon Button` | إجراء سريع (مايكروفون، رجوع، تعديل، إضافة) | 1, 2, 3 |
| `Pill / Chip` | فلتر، حالة، أو وسم سريع | 1, 2, 3 |
| `Full-width Primary Button` | الإجراء الرئيسي للشاشة (CTA واحد فقط لكل شاشة) | 1, 3 |
| `Map Pin (filled / outline variants)` | تمييز نقطتين على الخريطة | 1 |
| `Segmented Icon Group` | تبديل بين فئات (نوع النقل) | 2 |
| `Vertical Timeline Indicator` | تمثيل بداية/نهاية رحلة عموديًا | 2 |
| `Horizontal Progress Line Connector` | تمثيل بداية/نهاية رحلة أفقيًا | 3 |
| `Price Badge` | إبراز السعر داخل بطاقة | 2 |
| `Status Pill` | إبراز معلومة واحدة هامة (رقم المقعد) | 3 |
| `Soft Divider` | فصل خفيف داخل بطاقة واحدة | 2, 3 |
| `Dashed/Perforated Divider` | فصل بمظهر "تذكرة" | 3 |
| `Barcode / QR Visual` | تمثيل تذكرة قابلة للفحص | 3 |
| `Label + Value Stack` | عرض زوج (تسمية + قيمة) رأسيًا | 3 |

---

## 5. مبادئ يجب الحفاظ عليها عند التوسّع لشاشات أخرى | Principles to Preserve When Extending to Other Screens

**عربي:**
1. عنصر تفاعلي رئيسي واحد بارز فقط لكل شاشة (لا أكثر من CTA أساسي واحد).
2. كل تجميع منطقي = بطاقة واحدة بزوايا دائرية كبيرة، لا حدود خطية — الفصل بالظل والمساحة فقط.
3. ثنائية النقطة المملوءة/المفرّغة (filled/outline dot) هي اللغة البصرية الموحّدة لأي "بداية → نهاية" (مسار على خريطة، توقيت رحلة، تقدّم حجز).
4. الأيقونات الدائرية المرتفعة (elevated circular icon buttons) تُستخدم فقط للإجراءات السريعة المتكررة (صوت، رجوع، تعديل، إضافة) — لا تُستخدم كأزرار أساسية.
5. أي بيانات قابلة للمسح أو التحقق (QR/Barcode) تُعرض دومًا في أسفل البطاقة، مفصولة بفاصل متقطع، لمحاكاة استعارة "التذكرة الفعلية".

**English:**
1. Exactly one prominent primary interactive element per screen (never more than one core CTA).
2. Every logical grouping = a single card with large rounded corners, no hard borders — separation achieved via shadow and spacing only.
3. The filled/outline dot pairing is the unified visual language for any "start → end" concept (a route on a map, a trip's time span, a booking's progress).
4. Elevated circular icon buttons are reserved for frequent quick actions (voice input, back, edit, add) — never used as primary buttons.
5. Any scannable/verifiable data (QR/Barcode) is always placed at the bottom of its card, separated by a dashed divider, to preserve the "physical ticket" metaphor.
