import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:firebase_core/firebase_core.dart';

// -----------------------------------------------------------------------------
// 1. التهيئة والتشغيل
// -----------------------------------------------------------------------------
bool isFirebaseInitialized = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const MainApp());

  try {
    await Firebase.initializeApp().timeout(const Duration(seconds: 3));
    isFirebaseInitialized = true;
  } catch (e) {
    isFirebaseInitialized = false;
    debugPrint('Running in offline/demo mode: $e');
  }
}

// -----------------------------------------------------------------------------
// 2. قاموس الترجمات الشامل (4 لغات حية)
// -----------------------------------------------------------------------------
final Map<String, Map<String, String>> translations = {
  'ar': {
    'app_title': 'هلا بيكم زوار الحسين',
    'welcome_badge': 'الشبكة الحية 2026',
    'welcome_head': 'أهلاً بك زائر الحسين (ع)',
    'welcome_sub': 'المنصة العالمية الموحدة لخدمة زوار الأربعين\nتنسيق المبيت، الخدمات المباشرة، والخريطة الحية',
    'quick_entry': 'الدخول المباشر كزائر',
    'live_mode': 'مباشر (سحابي)',
    'offline_mode': 'وضع الأوفلاين السريع',
    'all_mowkebs_ready': 'جميع مواكب العراق والدور المفتوحة في خدمتك على مدار الساعة.',
    'pole_calc_title': 'حاسبة طريق النجف - كربلاء',
    'pole_hint': 'أدخل رقم العمود الحالي (مثلاً 500)',
    'remaining': 'المتبقي',
    'poles': 'عمود',
    'distance': 'المسافة',
    'completed': 'مكتمل',
    'km': 'كم',
    'quick_services': 'الخدمات السريعة',
    'housing': 'المبيت والاستضافة',
    'housing_sub': 'بيوت ومواكب مجانية',
    'live_map': 'الخريطة الحية',
    'map_sub': 'أعمدة ومفارز طبية',
    'emergency_num': 'أرقام الطوارئ',
    'emergency_sub': 'إسعاف، شرطة، مفقودين',
    'ai_assistant': 'المساعد الذكي',
    'ai_sub': 'إجابات فورية للزائر',
    'home': 'الرئيسية',
    'housing_tab': 'المبيت',
    'map_tab': 'الخريطة',
    'guide_tab': 'الدليل',
    'assistant_tab': 'المساعد',
    'search_housing': 'ابحث عن موكب أو مكان مبيت...',
    'all_govs': 'جميع المحافظات',
    'add_host': 'إضافة دار استضافة',
    'available_beds': 'الأسِرّة المتاحة',
    'of': 'من',
    'book_bed': 'حجز سرير',
    'bed_booked_success': 'تم حجز السرير بنجاح! يرجى التواصل مع صاحب الدار.',
    'no_housing_found': 'لا توجد أماكن مبيت مطابقة للبحث حالياً.',
    'host_name': 'المستضيف',
    'address': 'العنوان',
    'phone': 'الهاتف',
    'publish_instantly': 'نشر الاستضافة الفورية',
    'emergency_contacts': 'أرقام الطوارئ المباشرة',
    'ambulance': 'الإسعاف الفوري',
    'police': 'الشرطة الاتحادية',
    'civil_defense': 'الدفاع المدني',
    'road_instructions': 'إرشادات ومعلومات الطريق',
    'lost_found_title': 'مراكز المفقودين',
    'lost_found_desc': 'تتواجد المراكز الرئيسية عند الأعمدة: 208، 521، 828، و1080.',
    'dist_time_title': 'المسافة والزمن',
    'dist_time_desc': 'طريق نجف-كربلاء 80 كم (1452 عموداً)، يحتاج عادةً 2 إلى 3 أيام سيراً.',
    'ai_welcome': 'السلام عليك يا زائر الحسين. أنا مساعدك الذكي، كيف يمكنني خدمتك في طريقك اليوم؟',
    'type_question': 'اكتب سؤالك هنا...',
    'call_now': 'الاتصال بالرقم',
  },
  'en': {
    'app_title': 'Welcome Pilgrims of Hussain',
    'welcome_badge': 'Live Network 2026',
    'welcome_head': 'Welcome Pilgrim of Hussain',
    'welcome_sub': 'Unified Global Platform for Arbaeen Pilgrims\nHousing coordination, live map & direct services',
    'quick_entry': 'Enter as Pilgrim',
    'live_mode': 'Live (Cloud)',
    'offline_mode': 'Fast Offline Mode',
    'all_mowkebs_ready': 'All Iraq Mowkebs & open houses are at your service 24/7.',
    'pole_calc_title': 'Najaf to Karbala Pole Calculator',
    'pole_hint': 'Enter current pole number (e.g. 500)',
    'remaining': 'Remaining',
    'poles': 'Poles',
    'distance': 'Distance',
    'completed': 'Completed',
    'km': 'km',
    'quick_services': 'Quick Services',
    'housing': 'Free Housing',
    'housing_sub': 'Free houses & Mowkebs',
    'live_map': 'Live Map',
    'map_sub': 'Poles & Medical posts',
    'emergency_num': 'Emergency Contacts',
    'emergency_sub': 'Ambulance, Police, Lost',
    'ai_assistant': 'AI Assistant',
    'ai_sub': 'Instant AI answers',
    'home': 'Home',
    'housing_tab': 'Housing',
    'map_tab': 'Map',
    'guide_tab': 'Guide',
    'assistant_tab': 'Assistant',
    'search_housing': 'Search Mowkeb or housing...',
    'all_govs': 'All Governorates',
    'add_host': 'Add Hosting House',
    'available_beds': 'Available Beds',
    'of': 'of',
    'book_bed': 'Book Bed',
    'bed_booked_success': 'Bed booked successfully! Please call the host.',
    'no_housing_found': 'No matching housing found.',
    'host_name': 'Host',
    'address': 'Address',
    'phone': 'Phone',
    'publish_instantly': 'Publish Instantly',
    'emergency_contacts': 'Direct Emergency Contacts',
    'ambulance': 'Ambulance',
    'police': 'Federal Police',
    'civil_defense': 'Civil Defense',
    'road_instructions': 'Road Guide & Info',
    'lost_found_title': 'Lost & Found Centers',
    'lost_found_desc': 'Main centers located at poles: 208, 521, 828, and 1080.',
    'dist_time_title': 'Distance & Time',
    'dist_time_desc': 'Najaf-Karbala road is 80 km (1452 poles), usually takes 2 to 3 days on foot.',
    'ai_welcome': 'Greetings Pilgrim of Hussain. I am your AI assistant, how can I serve you today?',
    'type_question': 'Type your question here...',
    'call_now': 'Call Number',
  },
  'fa': {
    'app_title': 'خوش آمدید زائران حسین',
    'welcome_badge': 'شبکه زنده ۲۰۲۶',
    'welcome_head': 'سلام بر زائر حسین (ع)',
    'welcome_sub': 'سامانه جهانی یکپارچه خادمان و زائران اربعین\nاسکان رایگان، نقشه زنده و خدمات فوری',
    'quick_entry': 'ورود مستقیم زائر',
    'live_mode': 'زنده (ابری)',
    'offline_mode': 'حالت آفلاین سریع',
    'all_mowkebs_ready': 'تمام مواکب و خانه‌های عراقی ۲۴ ساعته در خدمت شما هستند.',
    'pole_calc_title': 'محاسبه‌گر عمودهای نجف تا کربلا',
    'pole_hint': 'شماره عمود فعلی را وارد کنید (مثلاً ۵۰۰)',
    'remaining': 'باقیمانده',
    'poles': 'عمود',
    'distance': 'فاصله',
    'completed': 'طی شده',
    'km': 'کیلومتر',
    'quick_services': 'خدمات سریع',
    'housing': 'اسکان رایگان',
    'housing_sub': 'خانه‌ها و موکب‌ها',
    'live_map': 'نقشه زنده',
    'map_sub': 'عمودها و مراکز درمانی',
    'emergency_num': 'شماره‌های اضطراری',
    'emergency_sub': 'اورژانس، پلیس، گمشدگان',
    'ai_assistant': 'دستیار هوشمند',
    'ai_sub': 'پاسخ‌گویی فوری',
    'home': 'صفحه اصلی',
    'housing_tab': 'اسکان',
    'map_tab': 'نقشه',
    'guide_tab': 'راهنما',
    'assistant_tab': 'دستیار',
    'search_housing': 'جستجوی موکب یا خانه...',
    'all_govs': 'همه استان‌ها',
    'add_host': 'ثبت موکب/خانه',
    'available_beds': 'تخت‌های خالی',
    'of': 'از',
    'book_bed': 'رزرو تخت',
    'bed_booked_success': 'رزرو با موفقیت انجام شد! لطفاً با میزبان تماس بگیرید.',
    'no_housing_found': 'اسکان متناسب با جستجو پیدا نشد.',
    'host_name': 'میزبان',
    'address': 'آدرس',
    'phone': 'تلفن',
    'publish_instantly': 'ثبت فوری',
    'emergency_contacts': 'شماره‌های اضطراری مستقیم',
    'ambulance': 'اورژانس',
    'police': 'پلیس',
    'civil_defense': 'آتش‌نشانی',
    'road_instructions': 'راهنما و اطلاعات مسیر',
    'lost_found_title': 'مراکز گمشدگان',
    'lost_found_desc': 'مراکز اصلی در عمودهای ۲۰۸، ۵۲۱، ۸۲۸ و ۱۰۸۰ مستقر هستند.',
    'dist_time_title': 'مسافت و زمان',
    'dist_time_desc': 'مسیر نجف تا کربلا ۸۰ کیلومتر (۱۴۵۲ عمود) است و معمولاً ۲ تا ۳ روز طول می‌کشد.',
    'ai_welcome': 'سلام بر زائر حسین (ع). من دستیار هوشمند شما هستم، چگونه می‌توانم به شما کمک کنم؟',
    'type_question': 'سوال خود را اینجا بنویسید...',
    'call_now': 'تماس با شماره',
  },
  'ur': {
    'app_title': 'زائرین حسین کا استقبال ہے',
    'welcome_badge': 'لائیو نیٹ ورک 2026',
    'welcome_head': 'خوش آمدید زائر حسین (ع)',
    'welcome_sub': 'اربعین زائرین کے لیے عالمی پلیٹ فارم\nرہائش، لائیو نقشہ اور بلا معاوضہ خدمات',
    'quick_entry': 'بطور زائر داخل ہوں',
    'live_mode': 'لائیو (کلاؤڈ)',
    'offline_mode': 'آف لائن موڈ',
    'all_mowkebs_ready': 'عراق کے تمام مواکب اور گھر 24 گھنٹے آپ کی خدمت میں ہیں۔',
    'pole_calc_title': 'نجف تا کربلا ستون کیلکولیٹر',
    'pole_hint': 'موجودہ ستون نمبر درج کریں (مثلاً 500)',
    'remaining': 'باقی',
    'poles': 'ستون',
    'distance': 'فاصلہ',
    'completed': 'مکمل',
    'km': 'کلو میٹر',
    'quick_services': 'فوری خدمات',
    'housing': 'مفت رہائش',
    'housing_sub': 'مواکب اور گھر',
    'live_map': 'لائیو نقشہ',
    'map_sub': 'ستون اور طبی مراکز',
    'emergency_num': 'ہنگامی نمبرز',
    'emergency_sub': 'ایمبولینس، پولیس',
    'ai_assistant': 'اے آئی اسسٹنٹ',
    'ai_sub': 'فوری جوابات',
    'home': 'ہوم',
    'housing_tab': 'رہائش',
    'map_tab': 'نقشہ',
    'guide_tab': 'رہنما',
    'assistant_tab': 'اسسٹنٹ',
    'search_housing': 'موکب یا رہائش تلاش کریں...',
    'all_govs': 'تمام صوبے',
    'add_host': 'گھر شامل کریں',
    'available_beds': 'دستیاب بستر',
    'of': 'میں سے',
    'book_bed': 'بکنگ کریں',
    'bed_booked_success': 'بکنگ مکمل ہو گئی! میزبان سے رابطہ کریں۔',
    'no_housing_found': 'کوئی رہائش نہیں ملی۔',
    'host_name': 'میزبان',
    'address': 'پتہ',
    'phone': 'فون',
    'publish_instantly': 'فوری شائع کریں',
    'emergency_contacts': 'ہنگامی رابطہ نمبرز',
    'ambulance': 'ایمبولینس',
    'police': 'پولیس',
    'civil_defense': 'سول ڈیفنس',
    'road_instructions': 'راستے کی معلومات',
    'lost_found_title': 'گمشدہ مراکز',
    'lost_found_desc': 'مرکزی مراکز ستون: 208، 521، 828، اور 1080 پر واقع ہیں۔',
    'dist_time_title': 'فاصلہ اور وقت',
    'dist_time_desc': 'نجف تا کربلا راستہ 80 کلومیٹر (1452 ستون) ہے، پیدل 2 سے 3 دن لگتے ہیں۔',
    'ai_welcome': 'السلام علیکم زائر حسین (ع)۔ میں آپ کا اے آئی اسسٹنٹ ہوں، میں آپ کی کیا مدد کر سکتا ہوں؟',
    'type_question': 'اپنا سوال یہاں لکھیں...',
    'call_now': 'کال کریں',
  },
};

String tr(String key, String lang) {
  return translations[lang]?[key] ?? translations['ar']?[key] ?? key;
}

// -----------------------------------------------------------------------------
// 3. نماذج البيانات Data Models
// -----------------------------------------------------------------------------
class HostPlace {
  final String id;
  final String name;
  final String ownerName;
  final String governorate;
  final int poleNumber;
  int availableBeds;
  final int totalBeds;
  final String phone;
  final String address;
  final String imageUrl;
  final double lat;
  final double lng;
  final List<String> services;

  HostPlace({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.governorate,
    required this.poleNumber,
    required this.availableBeds,
    required this.totalBeds,
    required this.phone,
    required this.address,
    required this.imageUrl,
    required this.lat,
    required this.lng,
    required this.services,
  });
}

final List<HostPlace> mockHostsList = [
  HostPlace(
    id: '1',
    name: 'موكب ودار الإمام الحسين (ع)',
    ownerName: 'الحاج أبو أحمد الكربلائي',
    governorate: 'كربلاء المقدسة',
    poleNumber: 1400,
    availableBeds: 28,
    totalBeds: 50,
    phone: '07701234567',
    address: 'شارع السدرة - قرب المرقد الشريف',
    imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=800&q=80',
    lat: 32.6160,
    lng: 44.0250,
    services: ['وجبات طعام', 'تبريد ممتازة', 'غسيل ملابس', 'واي فاي'],
  ),
  HostPlace(
    id: '2',
    name: 'استضافة زوار أم البنين (ع)',
    ownerName: 'سيد علي الموسوي',
    governorate: 'النجف الأشرف',
    poleNumber: 208,
    availableBeds: 14,
    totalBeds: 30,
    phone: '07809876543',
    address: 'طريق النجف كربلاء - عمود 208',
    imageUrl: 'https://images.unsplash.com/photo-1590077428593-a55bb07c4665?auto=format&fit=crop&w=800&q=80',
    lat: 32.0000,
    lng: 44.3160,
    services: ['مفرزة طبية', 'مكان شحن هواتف', 'استراحة نوم'],
  ),
];

final List<String> iraqGovernorates = [
  'جميع المحافظات',
  'بغداد',
  'البصرة',
  'كربلاء المقدسة',
  'النجف الأشرف',
  'ذي قار (الناصرية)',
  'ميسان (العمارة)',
  'المثنى (السماوة)',
  'القادسية (الديوانية)',
  'بابل (الحلة)',
  'واسط (الكوت)',
  'ديالى',
  'الأنبار',
  'صلاح الدين',
  'كركوك',
  'نينوى (الموصل)',
  'أربيل',
  'السليمانية',
  'دهوك',
];

// -----------------------------------------------------------------------------
// 4. التطبيق الرئيسي Theme & Root
// -----------------------------------------------------------------------------
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  String _currentLang = 'ar';

  void _changeLang(String lang) {
    setState(() => _currentLang = lang);
  }

  @override
  Widget build(BuildContext context) {
    bool isRtl = _currentLang == 'ar' || _currentLang == 'fa' || _currentLang == 'ur';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: tr('app_title', _currentLang),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        primaryColor: const Color(0xFF10B981),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF10B981),
          secondary: Color(0xFFF59E0B),
          surface: Color(0xFF131C2E),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF131C2E),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF090D16),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: WelcomeScreen(
          currentLang: _currentLang,
          onLanguageChanged: _changeLang,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 5. واجهة الترحيب التفاعلية Welcome Screen
// -----------------------------------------------------------------------------
class WelcomeScreen extends StatelessWidget {
  final String currentLang;
  final Function(String) onLanguageChanged;

  const WelcomeScreen({super.key, required this.currentLang, required this.onLanguageChanged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF062D23), Color(0xFF090D16), Color(0xFF050811)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(radius: 4, backgroundColor: Color(0xFF10B981)),
                            const SizedBox(width: 8),
                            Text(tr('welcome_badge', currentLang), style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      DropdownButton<String>(
                        value: currentLang,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFF131C2E),
                        icon: const Icon(Icons.language_rounded, color: Color(0xFF10B981)),
                        onChanged: (val) => val != null ? onLanguageChanged(val) : null,
                        items: const [
                          DropdownMenuItem(value: 'ar', child: Text('العربية 🇮🇶')),
                          DropdownMenuItem(value: 'en', child: Text('English 🇬🇧')),
                          DropdownMenuItem(value: 'fa', child: Text('فارسی 🇮🇷')),
                          DropdownMenuItem(value: 'ur', child: Text('اردو 🇵🇰')),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF047857)]),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                    child: const Icon(Icons.mosque_rounded, size: 70, color: Colors.white),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    tr('app_title', currentLang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr('welcome_sub', currentLang),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, height: 1.6),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        elevation: 10,
                        shadowColor: const Color(0xFF10B981).withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainShellScreen(
                              currentLang: currentLang,
                              onLanguageChanged: onLanguageChanged,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(tr('quick_entry', currentLang), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 6. الهيكل الرئيسي Navigation Shell
// -----------------------------------------------------------------------------
class MainShellScreen extends StatefulWidget {
  final String currentLang;
  final Function(String) onLanguageChanged;

  const MainShellScreen({super.key, required this.currentLang, required this.onLanguageChanged});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    bool isRtl = widget.currentLang == 'ar' || widget.currentLang == 'fa' || widget.currentLang == 'ur';

    final List<Widget> pages = [
      HomeScreen(currentLang: widget.currentLang, onTabSelect: _navigateToTab),
      AccommodationScreen(currentLang: widget.currentLang),
      const MapInteractiveScreen(),
      PilgrimGuideScreen(currentLang: widget.currentLang),
      AiAssistantScreen(currentLang: widget.currentLang),
    ];

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mosque, color: Color(0xFF10B981), size: 22),
              const SizedBox(width: 8),
              Text(tr('app_title', widget.currentLang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.language_rounded, color: Color(0xFF10B981)),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: const Color(0xFF131C2E),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                  builder: (_) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('اختر اللغة / Select Language', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      ListTile(title: const Text('العربية 🇮🇶'), onTap: () { widget.onLanguageChanged('ar'); Navigator.pop(context); }),
                      ListTile(title: const Text('English 🇬🇧'), onTap: () { widget.onLanguageChanged('en'); Navigator.pop(context); }),
                      ListTile(title: const Text('فارسی 🇮🇷'), onTap: () { widget.onLanguageChanged('fa'); Navigator.pop(context); }),
                      ListTile(title: const Text('اردو 🇵🇰'), onTap: () { widget.onLanguageChanged('ur'); Navigator.pop(context); }),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: pages[_currentIndex],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF131C2E),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _navigateToTab,
            backgroundColor: Colors.transparent,
            selectedItemColor: const Color(0xFF10B981),
            unselectedItemColor: Colors.grey.shade500,
            type: BottomNavigationBarType.fixed,
            selectedFontSize: 12,
            unselectedFontSize: 11,
            items: [
              BottomNavigationBarItem(icon: const Icon(Icons.grid_view_rounded), label: tr('home', widget.currentLang)),
              BottomNavigationBarItem(icon: const Icon(Icons.king_bed_rounded), label: tr('housing_tab', widget.currentLang)),
              BottomNavigationBarItem(icon: const Icon(Icons.map_rounded), label: tr('map_tab', widget.currentLang)),
              BottomNavigationBarItem(icon: const Icon(Icons.explore_rounded), label: tr('guide_tab', widget.currentLang)),
              BottomNavigationBarItem(icon: const Icon(Icons.smart_toy_rounded), label: tr('assistant_tab', widget.currentLang)),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 7. الشاشة الرئيسية Home Screen
// -----------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  final String currentLang;
  final Function(int) onTabSelect;

  const HomeScreen({super.key, required this.currentLang, required this.onTabSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF047857), Color(0xFF10B981)]),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        isFirebaseInitialized ? tr('live_mode', currentLang) : tr('offline_mode', currentLang),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.favorite_rounded, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 12),
                Text(tr('welcome_head', currentLang), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 6),
                Text(tr('all_mowkebs_ready', currentLang), style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          PoleCalculatorWidget(currentLang: currentLang),
          const SizedBox(height: 24),

          Text(tr('quick_services', currentLang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.3,
            children: [
              _buildFeatureCard(
                icon: Icons.king_bed_rounded,
                title: tr('housing', currentLang),
                subtitle: tr('housing_sub', currentLang),
                color: const Color(0xFFF59E0B),
                onTap: () => onTabSelect(1),
              ),
              _buildFeatureCard(
                icon: Icons.map_rounded,
                title: tr('live_map', currentLang),
                subtitle: tr('map_sub', currentLang),
                color: const Color(0xFF10B981),
                onTap: () => onTabSelect(2),
              ),
              _buildFeatureCard(
                icon: Icons.phone_in_talk_rounded,
                title: tr('emergency_num', currentLang),
                subtitle: tr('emergency_sub', currentLang),
                color: const Color(0xFFEF4444),
                onTap: () => onTabSelect(3),
              ),
              _buildFeatureCard(
                icon: Icons.smart_toy_rounded,
                title: tr('ai_assistant', currentLang),
                subtitle: tr('ai_sub', currentLang),
                color: const Color(0xFF3B82F6),
                onTap: () => onTabSelect(4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF131C2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 8. حاسبة الأعمدة المترجمة Pole Calculator
// -----------------------------------------------------------------------------
class PoleCalculatorWidget extends StatefulWidget {
  final String currentLang;

  const PoleCalculatorWidget({super.key, required this.currentLang});

  @override
  State<PoleCalculatorWidget> createState() => _PoleCalculatorWidgetState();
}

class _PoleCalculatorWidgetState extends State<PoleCalculatorWidget> {
  final TextEditingController _poleController = TextEditingController();
  int? _currentPole;

  @override
  Widget build(BuildContext context) {
    const int totalPoles = 1452;
    final int remainingPoles = _currentPole != null ? (totalPoles - _currentPole!).clamp(0, totalPoles) : totalPoles;
    final double remainingKm = (remainingPoles * 0.05);
    final double progressPercent = _currentPole != null ? (_currentPole! / totalPoles).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.add_location_alt_rounded, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Text(tr('pole_calc_title', widget.currentLang), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _poleController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: tr('pole_hint', widget.currentLang),
              filled: true,
              fillColor: Colors.black26,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: (val) => setState(() => _currentPole = int.tryParse(val)),
          ),
          if (_currentPole != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progressPercent,
                minHeight: 8,
                backgroundColor: Colors.white10,
                color: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${tr('remaining', widget.currentLang)}: $remainingPoles ${tr('poles', widget.currentLang)}', style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
                Text('${tr('distance', widget.currentLang)}: ~${remainingKm.toStringAsFixed(1)} ${tr('km', widget.currentLang)}', style: const TextStyle(color: Colors.white70)),
                Text('${(progressPercent * 100).toInt()}% ${tr('completed', widget.currentLang)}', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 9. شاشة المبيت والاستضافة Housing Screen
// -----------------------------------------------------------------------------
class AccommodationScreen extends StatefulWidget {
  final String currentLang;

  const AccommodationScreen({super.key, required this.currentLang});

  @override
  State<AccommodationScreen> createState() => _AccommodationScreenState();
}

class _AccommodationScreenState extends State<AccommodationScreen> {
  String _selectedGov = 'جميع المحافظات';
  String _searchQuery = '';

  void _showPhoneDialog(String phone, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF131C2E),
        title: Text(name),
        content: Text('${tr('phone', widget.currentLang)}: $phone'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق', style: TextStyle(color: Color(0xFF10B981))),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<HostPlace> filteredHosts = mockHostsList.where((host) {
      bool matchesGov = _selectedGov == 'جميع المحافظات' || host.governorate == _selectedGov;
      bool matchesSearch = host.name.contains(_searchQuery) || host.address.contains(_searchQuery);
      return matchesGov && matchesSearch;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: tr('search_housing', widget.currentLang),
                    prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF131C2E),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.add_home_rounded, color: Colors.white),
                onPressed: () => _showAddHostBottomSheet(context),
              )
            ],
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: iraqGovernorates.length,
              itemBuilder: (context, index) {
                final gov = iraqGovernorates[index];
                final isSelected = gov == _selectedGov;
                return Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(gov == 'جميع المحافظات' ? tr('all_govs', widget.currentLang) : gov),
                    selectedColor: const Color(0xFF10B981),
                    backgroundColor: const Color(0xFF131C2E),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onSelected: (val) => setState(() => _selectedGov = gov),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: filteredHosts.isEmpty
                ? Center(child: Text(tr('no_housing_found', widget.currentLang)))
                : ListView.builder(
                    itemCount: filteredHosts.length,
                    itemBuilder: (context, index) {
                      final host = filteredHosts[index];
                      return _buildHostCard(host);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHostCard(HostPlace host) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF131C2E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                child: Image.network(
                  host.imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 160, color: Colors.black38, child: const Icon(Icons.home_rounded, size: 50)),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(12)),
                  child: Text(host.governorate, style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(host.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${tr('host_name', widget.currentLang)}: ${host.ownerName}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text('${tr('address', widget.currentLang)}: ${host.address}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('available_beds', widget.currentLang), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        Text('${host.availableBeds} ${tr('of', widget.currentLang)} ${host.totalBeds}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: host.availableBeds > 0 ? const Color(0xFF10B981) : Colors.redAccent)),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          style: IconButton.styleFrom(backgroundColor: Colors.white10),
                          icon: const Icon(Icons.phone_rounded, color: Color(0xFF10B981)),
                          onPressed: () => _showPhoneDialog(host.phone, host.name),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: host.availableBeds > 0 ? const Color(0xFF10B981) : Colors.grey,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: host.availableBeds > 0
                              ? () {
                                  setState(() => host.availableBeds--);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(tr('bed_booked_success', widget.currentLang))),
                                  );
                                }
                              : null,
                          child: Text(tr('book_bed', widget.currentLang), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        )
                      ],
                    )
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showAddHostBottomSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final ownerCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final bedsCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    String selectedGov = iraqGovernorates[3];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF131C2E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('add_host', widget.currentLang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGov,
                dropdownColor: const Color(0xFF131C2E),
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: iraqGovernorates.where((g) => g != 'جميع المحافظات').map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => selectedGov = v!,
              ),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: tr('housing', widget.currentLang), border: const OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: ownerCtrl, decoration: InputDecoration(labelText: tr('host_name', widget.currentLang), border: const OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: tr('phone', widget.currentLang), border: const OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: bedsCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('available_beds', widget.currentLang), border: const OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: addressCtrl, decoration: InputDecoration(labelText: tr('address', widget.currentLang), border: const OutlineInputBorder())),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                  onPressed: () {
                    if (nameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
                      setState(() {
                        mockHostsList.add(HostPlace(
                          id: DateTime.now().toString(),
                          name: nameCtrl.text,
                          ownerName: ownerCtrl.text,
                          governorate: selectedGov,
                          poleNumber: 0,
                          availableBeds: int.tryParse(bedsCtrl.text) ?? 10,
                          totalBeds: int.tryParse(bedsCtrl.text) ?? 10,
                          phone: phoneCtrl.text,
                          address: addressCtrl.text,
                          imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=800&q=80',
                          lat: 32.6160,
                          lng: 44.0250,
                          services: ['استراحة'],
                        ));
                      });
                      Navigator.pop(ctx);
                    }
                  },
                  child: Text(tr('publish_instantly', widget.currentLang), style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 10. شاشة الخريطة الحية Map Screen
// -----------------------------------------------------------------------------
class MapInteractiveScreen extends StatelessWidget {
  const MapInteractiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const center = LatLng(32.3500, 44.1500);

    List<Marker> markers = mockHostsList.map((host) {
      return Marker(
        point: LatLng(host.lat, host.lng),
        width: 45,
        height: 45,
        child: GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: const Color(0xFF131C2E),
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (_) => Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(host.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('المستضيف: ${host.ownerName}', style: const TextStyle(color: Colors.grey)),
                    Text('الأسِرّة المتاحة: ${host.availableBeds}', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                    Text('الهاتف: ${host.phone}', style: const TextStyle(color: Colors.lightBlueAccent)),
                  ],
                ),
              ),
            );
          },
          child: Container(
            decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)]),
            child: const Icon(Icons.king_bed_rounded, color: Colors.white, size: 26),
          ),
        ),
      );
    }).toList();

    return FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: 8.5),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.zowar_app',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// 11. دليل الطوارئ المترجم Pilgrim Guide
// -----------------------------------------------------------------------------
class PilgrimGuideScreen extends StatelessWidget {
  final String currentLang;

  const PilgrimGuideScreen({super.key, required this.currentLang});

  void _showNumDialog(BuildContext context, String title, String number) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF131C2E),
        title: Text(title),
        content: Text('${tr('phone', currentLang)}: $number'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق', style: TextStyle(color: Color(0xFF10B981))),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(tr('emergency_contacts', currentLang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildEmergencyCard(context, tr('ambulance', currentLang), '122', Icons.medical_services_rounded, Colors.redAccent),
        _buildEmergencyCard(context, tr('police', currentLang), '104', Icons.local_police_rounded, Colors.blueAccent),
        _buildEmergencyCard(context, tr('civil_defense', currentLang), '115', Icons.fire_truck_rounded, Colors.orangeAccent),
        const SizedBox(height: 24),
        Text(tr('road_instructions', currentLang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildInfoTile(tr('lost_found_title', currentLang), tr('lost_found_desc', currentLang)),
        _buildInfoTile(tr('dist_time_title', currentLang), tr('dist_time_desc', currentLang)),
      ],
    );
  }

  Widget _buildEmergencyCard(BuildContext context, String title, String number, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: const Color(0xFF131C2E), borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(number, style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold)),
        onTap: () => _showNumDialog(context, title, number),
      ),
    );
  }

  Widget _buildInfoTile(String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF131C2E), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 12. المساعد الذكي متعدد اللغات AI Assistant
// -----------------------------------------------------------------------------
class AiAssistantScreen extends StatefulWidget {
  final String currentLang;

  const AiAssistantScreen({super.key, required this.currentLang});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _ctrl = TextEditingController();
  late List<Map<String, String>> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [
      {'sender': 'ai', 'text': tr('ai_welcome', widget.currentLang)}
    ];
  }

  void _sendMsg([String? text]) {
    final query = text ?? _ctrl.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': query});
      if (text == null) _ctrl.clear();
    });

    Future.delayed(const Duration(milliseconds: 400), () {
      String response = tr('all_mowkebs_ready', widget.currentLang);
      if (query.contains('عمود') || query.toLowerCase().contains('pole')) {
        response = tr('dist_time_desc', widget.currentLang);
      } else if (query.contains('مبيت') || query.toLowerCase().contains('housing')) {
        response = tr('no_housing_found', widget.currentLang);
      }

      setState(() {
        _messages.add({'sender': 'ai', 'text': response});
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, i) {
              final isUser = _messages[i]['sender'] == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFF10B981) : const Color(0xFF131C2E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(_messages[i]['text']!, style: const TextStyle(color: Colors.white, fontSize: 14)),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          color: const Color(0xFF131C2E),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: InputDecoration(hintText: tr('type_question', widget.currentLang), border: InputBorder.none),
                  onSubmitted: (_) => _sendMsg(),
                ),
              ),
              IconButton(icon: const Icon(Icons.send_rounded, color: Color(0xFF10B981)), onPressed: () => _sendMsg()),
            ],
          ),
        )
      ],
    );
  }
}