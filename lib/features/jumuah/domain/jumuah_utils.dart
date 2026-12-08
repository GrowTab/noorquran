bool isFriday(DateTime date) => date.weekday == DateTime.friday;

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const String duroodArabic = 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ';
const String duroodTransliteration = 'Allahumma salli ala Muhammadin wa ala ali Muhammad';

/// Friday checklist (English, Urdu). Order is the order shown.
const List<({String en, String ur})> kJumuahChecklist = [
  (en: 'Ghusl (bath) and clean clothes', ur: 'غسل اور صاف کپڑے'),
  (en: 'Use perfume (attar) and miswak', ur: 'خوشبو اور مسواک کا استعمال'),
  (en: 'Read Surah Al Kahf', ur: 'سورۃ الکہف کی تلاوت'),
  (en: 'Go early to the mosque', ur: 'جلدی مسجد جانا'),
  (en: 'Send blessings (durood) on the Prophet', ur: 'نبی کریم ﷺ پر درود'),
  (en: 'Make dua in the last hour before Maghrib', ur: 'مغرب سے پہلے آخری گھڑی میں دعا'),
];
