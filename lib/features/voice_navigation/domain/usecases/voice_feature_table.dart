import '../entities/voice_locale.dart';

/// Every app screen/feature that can be opened by voice, with the phrases a
/// user may say for it. Longer phrases win over shorter ones, so "morning
/// azkar" beats "dua". Screens already handled by the main phrase table
/// (Home, Quran, Search, Bookmarks, Downloads, Settings, Prayer Times, Qibla,
/// Learn Quran) are intentionally not repeated here.
class VoiceFeature {
  final String id;
  final Map<VoiceLocale, List<String>> phrases;

  const VoiceFeature(this.id, this.phrases);
}

const List<VoiceFeature> kVoiceFeatures = [
  VoiceFeature('continueReading', {
    VoiceLocale.en: ['continue reading', 'continue where i left off', 'where i left off', 'last read'],
    VoiceLocale.ur: ['پڑھنا جاری رکھیں', 'آخری پڑھائی', 'جہاں چھوڑا تھا'],
    VoiceLocale.ar: ['تابع القراءة', 'آخر قراءة'],
  }),
  VoiceFeature('hifz', {
    VoiceLocale.en: ['hifz', 'memorization', 'memorisation', 'memorize', 'memorise'],
    VoiceLocale.ur: ['حفظ'],
    VoiceLocale.ar: ['الحفظ', 'حفظ'],
  }),
  VoiceFeature('tasbih', {
    VoiceLocale.en: ['tasbih', 'tasbeeh', 'tasbeh', 'tasbih counter', 'dhikr', 'zikr'],
    VoiceLocale.ur: ['تسبیح', 'ذکر'],
    VoiceLocale.ar: ['التسبيح', 'تسبيح', 'سبحة'],
  }),
  VoiceFeature('azkarMorning', {
    VoiceLocale.en: ['morning azkar', 'morning adhkar', 'morning dua', 'morning duas', 'morning supplications'],
    VoiceLocale.ur: ['صبح کے اذکار', 'صبح کی دعائیں', 'صبح کی دعا'],
    VoiceLocale.ar: ['أذكار الصباح'],
  }),
  VoiceFeature('azkarEvening', {
    VoiceLocale.en: ['evening azkar', 'evening adhkar', 'evening dua', 'evening duas', 'evening supplications'],
    VoiceLocale.ur: ['شام کے اذکار', 'شام کی دعائیں', 'شام کی دعا'],
    VoiceLocale.ar: ['أذكار المساء'],
  }),
  VoiceFeature('azkarDaily', {
    VoiceLocale.en: ['daily dua', 'daily duas', 'azkar', 'adhkar', 'daily supplications'],
    VoiceLocale.ur: ['روزمرہ کی دعائیں', 'روزانہ کی دعائیں', 'اذکار'],
    VoiceLocale.ar: ['الأذكار', 'أدعية يومية'],
  }),
  VoiceFeature('duaMoments', {
    VoiceLocale.en: ['dua of the moment', 'dua', 'duas', 'supplication', 'supplications'],
    VoiceLocale.ur: ['موقع کی دعا', 'دعا', 'دعائیں'],
    VoiceLocale.ar: ['دعاء', 'الدعاء', 'أدعية'],
  }),
  VoiceFeature('zakat', {
    VoiceLocale.en: ['zakat', 'zakah', 'zakaat'],
    VoiceLocale.ur: ['زکوٰۃ', 'زکوۃ', 'زکات'],
    VoiceLocale.ar: ['الزكاة', 'زكاة'],
  }),
  VoiceFeature('calendar', {
    VoiceLocale.en: ['islamic calendar', 'hijri calendar', 'hijri date', 'islamic date', 'calendar'],
    VoiceLocale.ur: ['اسلامی کیلنڈر', 'ہجری کیلنڈر', 'کیلنڈر'],
    VoiceLocale.ar: ['التقويم الهجري', 'التقويم'],
  }),
  VoiceFeature('jumuah', {
    VoiceLocale.en: ['jumuah', 'jummah', 'jumma', 'friday prayer', 'friday'],
    VoiceLocale.ur: ['جمعہ', 'جمعے'],
    VoiceLocale.ar: ['الجمعة', 'يوم الجمعة'],
  }),
  VoiceFeature('recitationChecker', {
    VoiceLocale.en: ['recitation checker', 'check my recitation', 'recitation check', 'tajweed checker'],
    VoiceLocale.ur: ['تلاوت چیک', 'تلاوت چیکر', 'میری تلاوت چیک'],
    VoiceLocale.ar: ['مدقق التلاوة'],
  }),
  VoiceFeature('arQibla', {
    VoiceLocale.en: ['ar qibla', 'camera qibla', 'augmented reality qibla'],
    VoiceLocale.ur: ['کیمرہ قبلہ'],
    VoiceLocale.ar: ['القبلة بالكاميرا'],
  }),
  VoiceFeature('mosques', {
    VoiceLocale.en: ['nearby mosques', 'mosques near me', 'mosque near me', 'nearest mosque', 'mosques', 'mosque', 'masjid'],
    VoiceLocale.ur: ['قریبی مساجد', 'قریبی مسجد', 'مساجد', 'مسجد'],
    VoiceLocale.ar: ['المساجد القريبة', 'مساجد', 'مسجد'],
  }),
  VoiceFeature('names', {
    VoiceLocale.en: ['names of allah', '99 names', 'ninety nine names', 'asma ul husna', 'divine names', 'beautiful names'],
    VoiceLocale.ur: ['اللہ کے نام', 'اسماء الحسنی', 'اسماء الحسنیٰ', 'ننانوے نام'],
    VoiceLocale.ar: ['أسماء الله الحسنى', 'أسماء الله'],
  }),
  VoiceFeature('tools', {
    VoiceLocale.en: ['islamic tools', 'tools'],
    VoiceLocale.ur: ['اسلامی ٹولز', 'ٹولز'],
    VoiceLocale.ar: ['أدوات إسلامية'],
  }),
  VoiceFeature('achievements', {
    VoiceLocale.en: ['achievements', 'achievement', 'badges', 'rewards'],
    VoiceLocale.ur: ['کامیابیاں', 'اعزازات'],
    VoiceLocale.ar: ['الإنجازات'],
  }),
  VoiceFeature('topics', {
    VoiceLocale.en: ['quran topics', 'topics'],
    VoiceLocale.ur: ['موضوعات', 'قرآنی موضوعات'],
    VoiceLocale.ar: ['المواضيع'],
  }),
  VoiceFeature('prayerSettings', {
    VoiceLocale.en: ['prayer settings', 'azan settings', 'adhan settings', 'prayer notifications', 'azan'],
    VoiceLocale.ur: ['نماز کی ترتیبات', 'اذان کی ترتیبات', 'اذان'],
    VoiceLocale.ar: ['إعدادات الصلاة', 'إعدادات الأذان'],
  }),
  VoiceFeature('prayerCalendar', {
    VoiceLocale.en: ['prayer calendar', 'monthly prayer times', 'prayer timetable', 'prayer timings calendar'],
    VoiceLocale.ur: ['نماز کیلنڈر', 'ماہانہ اوقات نماز'],
    VoiceLocale.ar: ['تقويم الصلاة'],
  }),
  VoiceFeature('prayerLocation', {
    VoiceLocale.en: ['prayer location', 'change location', 'set location', 'my location'],
    VoiceLocale.ur: ['مقام تبدیل', 'نماز کا مقام', 'لوکیشن'],
    VoiceLocale.ar: ['تغيير الموقع', 'الموقع'],
  }),
  VoiceFeature('quranIndex', {
    VoiceLocale.en: ['quran index', 'index'],
    VoiceLocale.ur: ['قرآن انڈیکس', 'فہرست', 'انڈیکس'],
    VoiceLocale.ar: ['فهرس القرآن', 'الفهرس'],
  }),
  VoiceFeature('rootWords', {
    VoiceLocale.en: ['root words', 'word roots', 'arabic roots', 'roots'],
    VoiceLocale.ur: ['جڑ الفاظ', 'مادہ', 'عربی جڑیں'],
    VoiceLocale.ar: ['جذور الكلمات'],
  }),
  VoiceFeature('readingProgress', {
    VoiceLocale.en: ['reading progress', 'my progress', 'reading stats', 'reading goal', 'progress'],
    VoiceLocale.ur: ['پڑھائی کی پیش رفت', 'پیش رفت', 'میری پیش رفت'],
    VoiceLocale.ar: ['تقدم القراءة', 'التقدم'],
  }),
  VoiceFeature('notes', {
    VoiceLocale.en: ['my notes', 'notes', 'note'],
    VoiceLocale.ur: ['نوٹس', 'میرے نوٹس'],
    VoiceLocale.ar: ['ملاحظاتي', 'الملاحظات'],
  }),
  VoiceFeature('favorites', {
    VoiceLocale.en: ['my favorites', 'my favourites', 'favorites', 'favourites'],
    VoiceLocale.ur: ['پسندیدہ سورتیں', 'میری پسندیدہ'],
    VoiceLocale.ar: ['المفضلات'],
  }),
  VoiceFeature('collections', {
    VoiceLocale.en: ['my collections', 'collections', 'collection'],
    VoiceLocale.ur: ['کلیکشنز', 'مجموعے'],
    VoiceLocale.ar: ['المجموعات'],
  }),
  VoiceFeature('juzList', {
    VoiceLocale.en: ['juz list', 'list of juz', 'all juz', 'para list', 'all paras', 'list of paras'],
    VoiceLocale.ur: ['پاروں کی فہرست', 'تمام پارے', 'سارے پارے'],
    VoiceLocale.ar: ['قائمة الأجزاء', 'الأجزاء'],
  }),
  VoiceFeature('library', {
    VoiceLocale.en: ['library', 'my library'],
    VoiceLocale.ur: ['لائبریری'],
    VoiceLocale.ar: ['المكتبة'],
  }),
  VoiceFeature('hadith', {
    VoiceLocale.en: ['hadith', 'hadiths', 'ahadith', 'hadees'],
    VoiceLocale.ur: ['حدیث', 'احادیث', 'حدیثیں'],
    VoiceLocale.ar: ['الحديث', 'حديث', 'الأحاديث'],
  }),
  VoiceFeature('tajweed', {
    VoiceLocale.en: ['tajweed', 'tajwid', 'tajweed rules'],
    VoiceLocale.ur: ['تجوید'],
    VoiceLocale.ar: ['التجويد', 'تجويد'],
  }),
  VoiceFeature('alphabet', {
    VoiceLocale.en: ['arabic alphabet', 'alphabet', 'arabic letters', 'letters'],
    VoiceLocale.ur: ['عربی حروف', 'حروف تہجی', 'حروف', 'عربی الفبا'],
    VoiceLocale.ar: ['الحروف العربية', 'الأبجدية'],
  }),
  VoiceFeature('harakat', {
    VoiceLocale.en: ['harakat', 'arabic vowels', 'vowels', 'diacritics'],
    VoiceLocale.ur: ['حرکات', 'اعراب'],
    VoiceLocale.ar: ['الحركات', 'التشكيل'],
  }),
  VoiceFeature('letterShapes', {
    VoiceLocale.en: ['letter shapes', 'shapes of letters'],
    VoiceLocale.ur: ['حروف کی شکلیں'],
    VoiceLocale.ar: ['أشكال الحروف'],
  }),
  VoiceFeature('joiningLetters', {
    VoiceLocale.en: ['joining letters', 'connecting letters'],
    VoiceLocale.ur: ['حروف ملانا', 'حروف جوڑنا'],
    VoiceLocale.ar: ['وصل الحروف'],
  }),
  VoiceFeature('pronunciation', {
    VoiceLocale.en: ['pronunciation', 'makharij'],
    VoiceLocale.ur: ['تلفظ', 'مخارج'],
    VoiceLocale.ar: ['النطق', 'المخارج'],
  }),
  VoiceFeature('learnReading', {
    VoiceLocale.en: ['reading practice', 'reading lessons', 'practice reading'],
    VoiceLocale.ur: ['پڑھنے کی مشق', 'ریڈنگ پریکٹس'],
    VoiceLocale.ar: ['تدريب القراءة'],
  }),
  VoiceFeature('learnSurahs', {
    VoiceLocale.en: ['short surahs', 'learn surahs', 'learn short surahs'],
    VoiceLocale.ur: ['چھوٹی سورتیں', 'سورتیں سیکھیں'],
    VoiceLocale.ar: ['السور القصيرة'],
  }),
  VoiceFeature('practice', {
    VoiceLocale.en: ['practice mode', 'practice'],
    VoiceLocale.ur: ['مشق', 'پریکٹس'],
    VoiceLocale.ar: ['التدريب'],
  }),
  VoiceFeature('dailyLessons', {
    VoiceLocale.en: ['daily lessons', 'daily lesson', 'todays lesson', "today's lesson"],
    VoiceLocale.ur: ['روزانہ سبق', 'آج کا سبق'],
    VoiceLocale.ar: ['الدروس اليومية', 'درس اليوم'],
  }),
  VoiceFeature('quiz', {
    VoiceLocale.en: ['quiz', 'test me', 'take a quiz'],
    VoiceLocale.ur: ['کوئز', 'امتحان'],
    VoiceLocale.ar: ['اختبار', 'مسابقة'],
  }),
  VoiceFeature('listeningSettings', {
    VoiceLocale.en: ['listening settings', 'listening experience', 'translation audio settings', 'listening mode settings'],
    VoiceLocale.ur: ['سننے کی ترتیبات', 'لسننگ سیٹنگز'],
    VoiceLocale.ar: ['إعدادات الاستماع'],
  }),
];
