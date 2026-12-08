import '../domain/dua_moment.dart';

const List<DuaMoment> kDuaMoments = [
  DuaMoment(
    id: 'waking',
    titleEn: 'Waking up',
    titleUr: 'صبح اٹھتے وقت',
    duas: [
      Dua(
        arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
        transliteration: 'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilayhin-nushur',
        english: 'All praise is for Allah who gave us life after causing us to die, and to Him is the resurrection.',
        urdu: 'تمام تعریفیں اللہ کے لیے ہیں جس نے ہمیں مارنے کے بعد زندہ کیا اور اسی کی طرف لوٹ کر جانا ہے۔',
        reference: 'Sahih al Bukhari',
      ),
    ],
  ),
  DuaMoment(
    id: 'sleep',
    titleEn: 'Before sleep',
    titleUr: 'سونے سے پہلے',
    duas: [
      Dua(
        arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
        transliteration: 'Bismika Allahumma amutu wa ahya',
        english: 'In Your name, O Allah, I die and I live.',
        urdu: 'اے اللہ! تیرے نام کے ساتھ میں مرتا ہوں اور جیتا ہوں۔',
        reference: 'Sahih al Bukhari',
      ),
    ],
  ),
  DuaMoment(
    id: 'after_prayer',
    titleEn: 'After prayer',
    titleUr: 'نماز کے بعد',
    duas: [
      Dua(
        arabic: 'أَسْتَغْفِرُ اللَّهَ',
        transliteration: 'Astaghfirullah',
        english: 'I seek forgiveness from Allah.',
        urdu: 'میں اللہ سے مغفرت مانگتا ہوں۔',
        reference: 'Sahih Muslim',
        repeat: 3,
      ),
      Dua(
        arabic: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
        transliteration: 'Allahumma antas-salam wa minkas-salam, tabarakta ya dhal-jalali wal-ikram',
        english: 'O Allah, You are Peace and from You comes peace. Blessed are You, O Possessor of majesty and honour.',
        urdu: 'اے اللہ! تو سلامتی والا ہے اور تجھی سے سلامتی ہے، تو بابرکت ہے اے جلال اور اکرام والے۔',
        reference: 'Sahih Muslim',
      ),
    ],
  ),
  DuaMoment(
    id: 'anxious',
    titleEn: 'Worry or anxiety',
    titleUr: 'پریشانی اور غم میں',
    duas: [
      Dua(
        arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
        transliteration: 'Allahumma inni a\'udhu bika minal-hammi wal-hazan, wal-\'ajzi wal-kasal, wal-bukhli wal-jubn, wa dala\'id-dayni wa ghalabatir-rijal',
        english: 'O Allah, I seek refuge in You from worry and grief, weakness and laziness, miserliness and cowardice, the burden of debt and being overpowered by men.',
        urdu: 'اے اللہ! میں تیری پناہ مانگتا ہوں فکر اور غم سے، عاجزی اور سستی سے، بخل اور بزدلی سے، قرض کے بوجھ اور لوگوں کے غلبے سے۔',
        reference: 'Sahih al Bukhari',
      ),
      Dua(
        arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
        transliteration: 'Hasbunallahu wa ni\'mal-wakil',
        english: 'Allah is sufficient for us, and He is the best disposer of affairs.',
        urdu: 'ہمیں اللہ کافی ہے اور وہ بہترین کارساز ہے۔',
        reference: 'Quran 3:173',
      ),
    ],
  ),
  DuaMoment(
    id: 'travel',
    titleEn: 'Before travel',
    titleUr: 'سفر سے پہلے',
    duas: [
      Dua(
        arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
        transliteration: 'Subhanal-ladhi sakh-khara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun',
        english: 'Glory to Him who has subjected this to us, and we could not have done it ourselves. And to our Lord we will surely return.',
        urdu: 'پاک ہے وہ ذات جس نے اسے ہمارے تابع کر دیا، ورنہ ہم اسے قابو میں نہ لا سکتے تھے، اور ہم اپنے رب ہی کی طرف لوٹنے والے ہیں۔',
        reference: 'Quran 43:13 to 14',
      ),
    ],
  ),
  DuaMoment(
    id: 'leaving_home',
    titleEn: 'Leaving home',
    titleUr: 'گھر سے نکلتے وقت',
    duas: [
      Dua(
        arabic: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        transliteration: 'Bismillah, tawakkaltu \'alallah, wa la hawla wa la quwwata illa billah',
        english: 'In the name of Allah, I trust in Allah, and there is no might or power except with Allah.',
        urdu: 'اللہ کے نام سے، میں نے اللہ پر بھروسا کیا، اور گناہ سے بچنے کی طاقت اور نیکی کی قوت اللہ ہی کی طرف سے ہے۔',
        reference: 'Sunan Abu Dawud, Tirmidhi',
      ),
    ],
  ),
  DuaMoment(
    id: 'eating',
    titleEn: 'Before and after eating',
    titleUr: 'کھانے سے پہلے اور بعد',
    duas: [
      Dua(
        arabic: 'بِسْمِ اللَّهِ',
        transliteration: 'Bismillah',
        english: 'In the name of Allah. (Before eating)',
        urdu: 'اللہ کے نام سے۔ (کھانے سے پہلے)',
        reference: 'Sunan Abu Dawud, Tirmidhi',
      ),
      Dua(
        arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
        transliteration: 'Alhamdu lillahil-ladhi at\'amana wa saqana wa ja\'alana muslimin',
        english: 'Praise be to Allah who fed us, gave us drink and made us Muslims. (After eating)',
        urdu: 'تمام تعریفیں اللہ کے لیے ہیں جس نے ہمیں کھلایا، پلایا اور مسلمان بنایا۔ (کھانے کے بعد)',
        reference: 'Sunan Abu Dawud, Tirmidhi',
      ),
    ],
  ),
  DuaMoment(
    id: 'friday',
    titleEn: 'Friday',
    titleUr: 'جمعہ',
    duas: [
      Dua(
        arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ',
        transliteration: 'Allahumma salli \'ala Muhammadin wa \'ala ali Muhammad',
        english: 'O Allah, send blessings upon Muhammad and the family of Muhammad. Send plenty of blessings on Fridays.',
        urdu: 'اے اللہ! محمد ﷺ اور آلِ محمد ﷺ پر رحمت نازل فرما۔ جمعہ کے دن کثرت سے درود پڑھیں۔',
        reference: 'Sunan Abu Dawud',
        repeat: 10,
      ),
    ],
  ),
  DuaMoment(
    id: 'sick',
    titleEn: 'Pain or illness',
    titleUr: 'درد یا بیماری میں',
    duas: [
      Dua(
        arabic: 'بِسْمِ اللَّهِ',
        transliteration: 'Bismillah',
        english: 'Place your hand where the pain is and say Bismillah three times, then seven times say the dua below.',
        urdu: 'جہاں درد ہو وہاں ہاتھ رکھ کر تین بار بسم اللہ پڑھیں، پھر سات بار نیچے دی گئی دعا پڑھیں۔',
        reference: 'Sahih Muslim',
        repeat: 3,
      ),
      Dua(
        arabic: 'أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ',
        transliteration: 'A\'udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir',
        english: 'I seek refuge in Allah and His power from the evil of what I feel and fear.',
        urdu: 'میں اللہ اور اس کی قدرت کی پناہ مانگتا ہوں اس تکلیف کے شر سے جو میں پاتا ہوں اور جس سے ڈرتا ہوں۔',
        reference: 'Sahih Muslim',
        repeat: 7,
      ),
    ],
  ),
  DuaMoment(
    id: 'rain',
    titleEn: 'When it rains',
    titleUr: 'بارش کے وقت',
    duas: [
      Dua(
        arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
        transliteration: 'Allahumma sayyiban nafi\'a',
        english: 'O Allah, make it a beneficial rain.',
        urdu: 'اے اللہ! اسے نفع بخش بارش بنا دے۔',
        reference: 'Sahih al Bukhari',
      ),
    ],
  ),
];
