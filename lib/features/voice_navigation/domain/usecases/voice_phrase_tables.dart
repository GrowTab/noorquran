import '../entities/voice_locale.dart';

/// Per-locale keyword tables used by [ParseVoiceCommand] to recognize
/// command *variations* instead of exact strings (e.g. "open Yasin", "take
/// me to Yasin", and "show Surah Yasin" all match the same `open` trigger
/// group). Add a new language by adding one more table here and to
/// [VoiceLocale] — nothing else in the parser needs to change.
class VoicePhraseTable {
  final List<String> fillerPrefixes;
  final List<String> openTriggers;
  final List<String> surahKeyword;
  final List<String> juzKeyword;
  final List<String> pageKeyword;
  final List<String> ayahKeyword;
  final List<String> thisWord;
  final List<String> playTriggers;
  final List<String> pauseTriggers;
  final List<String> resumeTriggers;
  final List<String> stopTriggers;
  final List<String> nextTriggers;
  final List<String> previousTriggers;
  final List<String> repeatTriggers;
  final List<String> speedTriggers;
  final List<String> sleepTimerTriggers;
  final List<String> bookmarkTriggers;
  final List<String> removeBookmarkTriggers;
  final List<String> favoriteTriggers;
  final List<String> searchTriggers;
  final List<String> arabicWord;
  final List<String> translationWord;
  final List<String> topicWord;
  final List<String> increaseFontTriggers;
  final List<String> decreaseFontTriggers;
  final List<String> nightModeTriggers;
  final List<String> lightModeTriggers;
  final List<String> scrollModeTriggers;
  final List<String> pageModeTriggers;
  final List<String> goBackTriggers;
  final List<String> returnHomeTriggers;
  final List<String> downloadTriggers;
  final Map<String, int> screenNames;

  const VoicePhraseTable({
    required this.fillerPrefixes,
    required this.openTriggers,
    required this.surahKeyword,
    required this.juzKeyword,
    required this.pageKeyword,
    required this.ayahKeyword,
    required this.thisWord,
    required this.playTriggers,
    required this.pauseTriggers,
    required this.resumeTriggers,
    required this.stopTriggers,
    required this.nextTriggers,
    required this.previousTriggers,
    required this.repeatTriggers,
    required this.speedTriggers,
    required this.sleepTimerTriggers,
    required this.bookmarkTriggers,
    required this.removeBookmarkTriggers,
    required this.favoriteTriggers,
    required this.searchTriggers,
    required this.arabicWord,
    required this.translationWord,
    required this.topicWord,
    required this.increaseFontTriggers,
    required this.decreaseFontTriggers,
    required this.nightModeTriggers,
    required this.lightModeTriggers,
    required this.scrollModeTriggers,
    required this.pageModeTriggers,
    required this.goBackTriggers,
    required this.returnHomeTriggers,
    required this.downloadTriggers,
    required this.screenNames,
  });
}

/// [screenNames] values are indices into this shared order, consumed by
/// `ParseVoiceCommand` to map a matched screen keyword to a
/// `VoiceCommandType.openX` without a locale-specific switch statement.
const List<String> kScreenNameOrder = [
  'home',
  'quran',
  'reader',
  'search',
  'bookmarks',
  'downloads',
  'settings',
  'prayerTimes',
  'qibla',
  'learnQuran',
];

const Map<VoiceLocale, VoicePhraseTable> kVoicePhraseTables = {
  VoiceLocale.en: VoicePhraseTable(
    fillerPrefixes: ['please', 'can you', 'could you', 'i want to', 'i would like to', 'hey', 'ok', 'okay'],
    openTriggers: ['open the', 'open', 'show me', 'show', 'take me to', 'navigate to', 'go to', 'go'],
    surahKeyword: ['surah', 'sura', 'soorah'],
    juzKeyword: ['juz', 'para', 'paara'],
    pageKeyword: ['page'],
    ayahKeyword: ['ayah', 'ayat', 'verse'],
    thisWord: ['this', 'current', 'that'],
    playTriggers: ['play', 'recite', 'start playing'],
    pauseTriggers: ['pause', 'hold on'],
    resumeTriggers: ['resume', 'continue playing', 'unpause'],
    stopTriggers: ['stop playing', 'stop'],
    nextTriggers: ['next ayah', 'next verse', 'skip', 'next'],
    previousTriggers: ['previous ayah', 'previous verse', 'go back one', 'previous'],
    repeatTriggers: ['repeat'],
    speedTriggers: ['playback speed', 'speed to', 'set speed'],
    sleepTimerTriggers: ['sleep timer', 'stop playing in', 'set sleep timer'],
    bookmarkTriggers: ['bookmark this verse', 'bookmark this ayah', 'bookmark', 'add this verse to favorites', 'add to favorites', 'save this verse'],
    removeBookmarkTriggers: ['remove bookmark', 'unbookmark', 'delete bookmark'],
    favoriteTriggers: ['favorite surah', 'favourite surah', 'favorite this surah', 'add surah to favorites'],
    searchTriggers: ['search for', 'search', 'find verses about', 'find verses on', 'find'],
    arabicWord: ['arabic'],
    translationWord: ['translation', 'english'],
    topicWord: ['topic', 'about'],
    increaseFontTriggers: ['increase font', 'bigger font', 'font size up', 'increase text size'],
    decreaseFontTriggers: ['decrease font', 'smaller font', 'font size down', 'decrease text size'],
    nightModeTriggers: ['dark mode', 'night mode', 'turn on dark mode'],
    lightModeTriggers: ['light mode', 'day mode', 'turn off dark mode'],
    scrollModeTriggers: ['scroll mode', 'scroll view'],
    pageModeTriggers: ['page mode', 'page view'],
    goBackTriggers: ['go back', 'back'],
    returnHomeTriggers: ['return home', 'go home', 'take me home'],
    downloadTriggers: ['download'],
    screenNames: {
      'home': 0,
      'quran': 1, 'the quran': 1,
      'reader': 2, 'reading': 2,
      'search': 3,
      'bookmarks': 4, 'my bookmarks': 4,
      'downloads': 5,
      'settings': 6,
      'prayer times': 7, 'prayer time': 7,
      'qibla': 8, 'qibla direction': 8, 'qibla compass': 8,
      'learn quran': 9, 'learn': 9,
    },
  ),
  VoiceLocale.ar: VoicePhraseTable(
    fillerPrefixes: ['من فضلك', 'هل يمكنك', 'أريد'],
    openTriggers: ['افتح', 'اذهب إلى', 'انتقل إلى', 'اعرض'],
    surahKeyword: ['سورة'],
    juzKeyword: ['جزء'],
    pageKeyword: ['صفحة'],
    ayahKeyword: ['آية', 'ايه'],
    thisWord: ['هذه', 'هذا'],
    playTriggers: ['شغل', 'ابدأ التلاوة', 'اقرأ'],
    pauseTriggers: ['إيقاف مؤقت', 'توقف مؤقت'],
    resumeTriggers: ['استئناف', 'أكمل'],
    stopTriggers: ['إيقاف', 'توقف'],
    nextTriggers: ['التالي', 'الآية التالية'],
    previousTriggers: ['السابق', 'الآية السابقة'],
    repeatTriggers: ['إعادة', 'كرر'],
    speedTriggers: ['سرعة التشغيل', 'اضبط السرعة'],
    sleepTimerTriggers: ['مؤقت النوم', 'مؤقت الإيقاف'],
    bookmarkTriggers: ['أضف إشارة مرجعية', 'ضع إشارة مرجعية', 'أضف إلى المفضلة'],
    removeBookmarkTriggers: ['احذف الإشارة المرجعية', 'إزالة الإشارة المرجعية'],
    favoriteTriggers: ['أضف السورة إلى المفضلة', 'سورة مفضلة'],
    searchTriggers: ['ابحث عن', 'ابحث', 'جد آيات عن'],
    arabicWord: ['عربي', 'عربية'],
    translationWord: ['ترجمة'],
    topicWord: ['موضوع'],
    increaseFontTriggers: ['تكبير الخط', 'كبّر الخط'],
    decreaseFontTriggers: ['تصغير الخط', 'صغّر الخط'],
    nightModeTriggers: ['الوضع الليلي', 'الوضع الداكن'],
    lightModeTriggers: ['الوضع النهاري', 'الوضع الفاتح'],
    scrollModeTriggers: ['وضع التمرير'],
    pageModeTriggers: ['وضع الصفحة'],
    goBackTriggers: ['رجوع', 'ارجع'],
    returnHomeTriggers: ['العودة للرئيسية', 'اذهب إلى الرئيسية'],
    downloadTriggers: ['تنزيل', 'تحميل'],
    screenNames: {
      'الرئيسية': 0,
      'القرآن': 1,
      'القارئ': 2, 'القراءة': 2,
      'البحث': 3,
      'الإشارات المرجعية': 4, 'المفضلة': 4,
      'التنزيلات': 5,
      'الإعدادات': 6,
      'أوقات الصلاة': 7,
      'القبلة': 8,
      'تعلم القرآن': 9,
    },
  ),
  VoiceLocale.ur: VoicePhraseTable(
    fillerPrefixes: ['براہ کرم', 'کیا آپ', 'میں چاہتا ہوں'],
    openTriggers: ['کھولیں', 'کھولو', 'کی طرف جائیں', 'دکھائیں'],
    surahKeyword: ['سورہ', 'سورة'],
    juzKeyword: ['پارہ', 'جزء'],
    pageKeyword: ['صفحہ'],
    ayahKeyword: ['آیت'],
    thisWord: ['یہ'],
    playTriggers: ['چلائیں', 'پڑھیں', 'تلاوت کریں'],
    pauseTriggers: ['روکیں', 'موقوف کریں'],
    resumeTriggers: ['جاری رکھیں', 'دوبارہ شروع کریں'],
    stopTriggers: ['بند کریں', 'رکیں'],
    nextTriggers: ['اگلی آیت', 'اگلا'],
    previousTriggers: ['پچھلی آیت', 'پچھلا'],
    repeatTriggers: ['دہرائیں', 'دوبارہ'],
    speedTriggers: ['رفتار', 'اسپیڈ سیٹ کریں'],
    sleepTimerTriggers: ['سلیپ ٹائمر', 'نیند کا ٹائمر'],
    bookmarkTriggers: ['بک مارک کریں', 'پسندیدہ میں شامل کریں'],
    removeBookmarkTriggers: ['بک مارک ہٹائیں', 'بک مارک حذف کریں'],
    favoriteTriggers: ['سورہ پسندیدہ بنائیں', 'پسندیدہ سورہ'],
    searchTriggers: ['تلاش کریں', 'ڈھونڈیں'],
    arabicWord: ['عربی'],
    translationWord: ['ترجمہ'],
    topicWord: ['موضوع'],
    increaseFontTriggers: ['فونٹ بڑا کریں', 'فونٹ سائز بڑھائیں'],
    decreaseFontTriggers: ['فونٹ چھوٹا کریں', 'فونٹ سائز کم کریں'],
    nightModeTriggers: ['رات کا موڈ', 'ڈارک موڈ'],
    lightModeTriggers: ['دن کا موڈ', 'لائٹ موڈ'],
    scrollModeTriggers: ['سکرول موڈ'],
    pageModeTriggers: ['صفحہ موڈ'],
    goBackTriggers: ['واپس جائیں', 'واپس'],
    returnHomeTriggers: ['گھر واپس جائیں', 'ہوم پر جائیں'],
    downloadTriggers: ['ڈاؤن لوڈ کریں', 'ڈاؤن لوڈ'],
    screenNames: {
      'ہوم': 0,
      'قرآن': 1,
      'ریڈر': 2, 'قرات': 2,
      'تلاش': 3,
      'بک مارکس': 4, 'پسندیدہ': 4,
      'ڈاؤن لوڈز': 5,
      'ترتیبات': 6,
      'اوقات نماز': 7,
      'قبلہ': 8,
      'قرآن سیکھیں': 9,
    },
  ),
};
