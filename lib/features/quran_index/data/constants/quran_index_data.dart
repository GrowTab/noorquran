import '../../domain/entities/index_entry.dart';

/// A curated Quran Index: notable Prophets, people, places, nations,
/// animals, mountains, objects, and events named or described in the
/// Quran, bundled as static reference data.
const List<IndexEntry> kQuranIndexData = [
  // Prophets
  IndexEntry(
    id: 'adam',
    category: QuranIndexCategory.prophets,
    name: 'Adam (AS)',
    description: 'The first human being and Prophet, created by Allah and taught the names of all things.',
    verses: [
      IndexVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 31),
      IndexVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 37),
      IndexVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 121),
    ],
  ),
  IndexEntry(
    id: 'nuh',
    category: QuranIndexCategory.prophets,
    name: 'Nuh / Noah (AS)',
    description: 'Prophet who built the Ark and survived the great Flood with the believers.',
    verses: [
      IndexVerseRef(surahNumber: 11, surahNameEnglish: 'Hud', ayahNumberInSurah: 37),
      IndexVerseRef(surahNumber: 11, surahNameEnglish: 'Hud', ayahNumberInSurah: 44),
      IndexVerseRef(surahNumber: 71, surahNameEnglish: 'Nooh', ayahNumberInSurah: 1),
    ],
  ),
  IndexEntry(
    id: 'ibrahim',
    category: QuranIndexCategory.prophets,
    name: 'Ibrahim / Abraham (AS)',
    description: 'The "Friend of Allah" who rebuilt the Kaaba and was saved from the fire.',
    verses: [
      IndexVerseRef(surahNumber: 21, surahNameEnglish: 'Al-Anbiyaa', ayahNumberInSurah: 69),
      IndexVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 124),
      IndexVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 127),
    ],
  ),
  IndexEntry(
    id: 'musa',
    category: QuranIndexCategory.prophets,
    name: 'Musa / Moses (AS)',
    description: 'Prophet sent to Pharaoh, given the Torah, and who parted the sea with his staff.',
    verses: [
      IndexVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 9),
      IndexVerseRef(surahNumber: 26, surahNameEnglish: "Ash-Shu'araa", ayahNumberInSurah: 63),
      IndexVerseRef(surahNumber: 28, surahNameEnglish: 'Al-Qasas', ayahNumberInSurah: 7),
    ],
  ),
  IndexEntry(
    id: 'isa',
    category: QuranIndexCategory.prophets,
    name: 'Isa / Jesus (AS)',
    description: 'Prophet born miraculously to Maryam, given the Injeel and the ability to heal by Allah\'s leave.',
    verses: [
      IndexVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 45),
      IndexVerseRef(surahNumber: 19, surahNameEnglish: 'Maryam', ayahNumberInSurah: 30),
      IndexVerseRef(surahNumber: 5, surahNameEnglish: 'Al-Maaida', ayahNumberInSurah: 110),
    ],
  ),
  IndexEntry(
    id: 'muhammad',
    category: QuranIndexCategory.prophets,
    name: 'Muhammad (SAW)',
    description: 'The final Prophet and Messenger, sent as a mercy to all the worlds.',
    verses: [
      IndexVerseRef(surahNumber: 33, surahNameEnglish: 'Al-Ahzaab', ayahNumberInSurah: 40),
      IndexVerseRef(surahNumber: 21, surahNameEnglish: 'Al-Anbiyaa', ayahNumberInSurah: 107),
      IndexVerseRef(surahNumber: 48, surahNameEnglish: 'Al-Fath', ayahNumberInSurah: 29),
    ],
  ),
  IndexEntry(
    id: 'yusuf',
    category: QuranIndexCategory.prophets,
    name: 'Yusuf / Joseph (AS)',
    description: 'Prophet whose story of trial and eventual reunion with his family is told in Surah Yusuf.',
    verses: [
      IndexVerseRef(surahNumber: 12, surahNameEnglish: 'Yusuf', ayahNumberInSurah: 4),
      IndexVerseRef(surahNumber: 12, surahNameEnglish: 'Yusuf', ayahNumberInSurah: 100),
    ],
  ),
  IndexEntry(
    id: 'yunus',
    category: QuranIndexCategory.prophets,
    name: 'Yunus / Jonah (AS)',
    description: 'Prophet swallowed by a great fish after leaving his people, later returned to them.',
    verses: [
      IndexVerseRef(surahNumber: 37, surahNameEnglish: 'As-Saaffaat', ayahNumberInSurah: 142),
      IndexVerseRef(surahNumber: 21, surahNameEnglish: 'Al-Anbiyaa', ayahNumberInSurah: 87),
    ],
  ),
  IndexEntry(
    id: 'sulaiman',
    category: QuranIndexCategory.prophets,
    name: 'Sulaiman / Solomon (AS)',
    description: 'Prophet-King given dominion over the wind, jinn, and the speech of birds and animals.',
    verses: [
      IndexVerseRef(surahNumber: 27, surahNameEnglish: 'An-Naml', ayahNumberInSurah: 16),
      IndexVerseRef(surahNumber: 34, surahNameEnglish: 'Saba', ayahNumberInSurah: 12),
    ],
  ),

  // People
  IndexEntry(
    id: 'maryam',
    category: QuranIndexCategory.people,
    name: 'Maryam / Mary',
    description: 'The mother of Isa (AS), the only woman named directly in the Quran, and a Surah bears her name.',
    verses: [
      IndexVerseRef(surahNumber: 19, surahNameEnglish: 'Maryam', ayahNumberInSurah: 16),
      IndexVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 42),
      IndexVerseRef(surahNumber: 66, surahNameEnglish: 'At-Tahrim', ayahNumberInSurah: 12),
    ],
  ),
  IndexEntry(
    id: 'firaun',
    category: QuranIndexCategory.people,
    name: "Fir'aun / Pharaoh",
    description: 'The tyrant king of Egypt who opposed Musa (AS) and drowned pursuing the Israelites.',
    verses: [
      IndexVerseRef(surahNumber: 28, surahNameEnglish: 'Al-Qasas', ayahNumberInSurah: 4),
      IndexVerseRef(surahNumber: 10, surahNameEnglish: 'Yunus', ayahNumberInSurah: 90),
    ],
  ),
  IndexEntry(
    id: 'luqman',
    category: QuranIndexCategory.people,
    name: 'Luqman',
    description: 'A wise man given wisdom by Allah, remembered for his counsel to his son.',
    verses: [
      IndexVerseRef(surahNumber: 31, surahNameEnglish: 'Luqman', ayahNumberInSurah: 12),
      IndexVerseRef(surahNumber: 31, surahNameEnglish: 'Luqman', ayahNumberInSurah: 13),
    ],
  ),
  IndexEntry(
    id: 'bilqis',
    category: QuranIndexCategory.people,
    name: 'Bilqis, Queen of Sheba',
    description: 'The ruler who corresponded with Sulaiman (AS) and later accepted his message.',
    verses: [
      IndexVerseRef(surahNumber: 27, surahNameEnglish: 'An-Naml', ayahNumberInSurah: 23),
      IndexVerseRef(surahNumber: 27, surahNameEnglish: 'An-Naml', ayahNumberInSurah: 44),
    ],
  ),

  // Places
  IndexEntry(
    id: 'makkah',
    category: QuranIndexCategory.places,
    name: 'Makkah',
    description: 'The sacred city home to the Kaaba, called "the Mother of Cities" in the Quran.',
    verses: [
      IndexVerseRef(surahNumber: 6, surahNameEnglish: "Al-An'aam", ayahNumberInSurah: 92),
      IndexVerseRef(surahNumber: 48, surahNameEnglish: 'Al-Fath', ayahNumberInSurah: 24),
    ],
  ),
  IndexEntry(
    id: 'masjid_al_aqsa',
    category: QuranIndexCategory.places,
    name: 'Masjid al-Aqsa',
    description: 'The "farthest mosque" to which the Prophet (SAW) journeyed during Al-Isra.',
    verses: [
      IndexVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 1),
    ],
  ),
  IndexEntry(
    id: 'mount_sinai',
    category: QuranIndexCategory.places,
    name: 'Mount Sinai (At-Tur)',
    description: 'The mountain where Allah spoke directly to Musa (AS).',
    verses: [
      IndexVerseRef(surahNumber: 19, surahNameEnglish: 'Maryam', ayahNumberInSurah: 52),
      IndexVerseRef(surahNumber: 95, surahNameEnglish: 'At-Tin', ayahNumberInSurah: 2),
    ],
  ),

  // Nations
  IndexEntry(
    id: 'aad',
    category: QuranIndexCategory.nations,
    name: "'Aad",
    description: 'The powerful nation of Prophet Hud (AS), destroyed by a violent windstorm.',
    verses: [
      IndexVerseRef(surahNumber: 7, surahNameEnglish: "Al-A'raaf", ayahNumberInSurah: 65),
      IndexVerseRef(surahNumber: 69, surahNameEnglish: 'Al-Haaqqa', ayahNumberInSurah: 6),
    ],
  ),
  IndexEntry(
    id: 'thamud',
    category: QuranIndexCategory.nations,
    name: 'Thamud',
    description: 'The nation of Prophet Saleh (AS), who hamstrung the she-camel and were destroyed.',
    verses: [
      IndexVerseRef(surahNumber: 7, surahNameEnglish: "Al-A'raaf", ayahNumberInSurah: 73),
      IndexVerseRef(surahNumber: 91, surahNameEnglish: 'Ash-Shams', ayahNumberInSurah: 11),
    ],
  ),
  IndexEntry(
    id: 'bani_israel',
    category: QuranIndexCategory.nations,
    name: "Bani Isra'il / Children of Israel",
    description: 'The nation descended from Yaqub (AS), addressed extensively throughout the Quran.',
    verses: [
      IndexVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 40),
      IndexVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 2),
    ],
  ),

  // Animals
  IndexEntry(
    id: 'camel_of_saleh',
    category: QuranIndexCategory.animals,
    name: "Naqat Allah — the She-Camel of Saleh",
    description: "A miraculous she-camel sent as a sign to Thamud; her killing brought their destruction.",
    verses: [
      IndexVerseRef(surahNumber: 91, surahNameEnglish: 'Ash-Shams', ayahNumberInSurah: 13),
      IndexVerseRef(surahNumber: 7, surahNameEnglish: "Al-A'raaf", ayahNumberInSurah: 73),
    ],
  ),
  IndexEntry(
    id: 'hoopoe',
    category: QuranIndexCategory.animals,
    name: 'The Hoopoe (Hudhud)',
    description: "The bird in Sulaiman's army that reported on the Queen of Sheba.",
    verses: [
      IndexVerseRef(surahNumber: 27, surahNameEnglish: 'An-Naml', ayahNumberInSurah: 20),
      IndexVerseRef(surahNumber: 27, surahNameEnglish: 'An-Naml', ayahNumberInSurah: 22),
    ],
  ),
  IndexEntry(
    id: 'ababil',
    category: QuranIndexCategory.animals,
    name: 'The Birds of Ababil',
    description: 'Flocks of birds Allah sent to repel the Army of the Elephant from the Kaaba.',
    verses: [
      IndexVerseRef(surahNumber: 105, surahNameEnglish: 'Al-Fil', ayahNumberInSurah: 3),
    ],
  ),

  // Mountains
  IndexEntry(
    id: 'judi',
    category: QuranIndexCategory.mountains,
    name: 'Mount Judi',
    description: "The mountain where Nuh's Ark came to rest after the Flood.",
    verses: [
      IndexVerseRef(surahNumber: 11, surahNameEnglish: 'Hud', ayahNumberInSurah: 44),
    ],
  ),

  // Objects
  IndexEntry(
    id: 'ark_of_nuh',
    category: QuranIndexCategory.objects,
    name: 'The Ark of Nuh',
    description: 'The vessel built by command of Allah that saved Nuh (AS) and the believers from the Flood.',
    verses: [
      IndexVerseRef(surahNumber: 11, surahNameEnglish: 'Hud', ayahNumberInSurah: 37),
      IndexVerseRef(surahNumber: 23, surahNameEnglish: 'Al-Muminoon', ayahNumberInSurah: 27),
    ],
  ),
  IndexEntry(
    id: 'staff_of_musa',
    category: QuranIndexCategory.objects,
    name: 'The Staff of Musa',
    description: "Musa's staff, which Allah turned into a serpent and used to part the sea.",
    verses: [
      IndexVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 17),
      IndexVerseRef(surahNumber: 26, surahNameEnglish: "Ash-Shu'araa", ayahNumberInSurah: 63),
    ],
  ),

  // Events
  IndexEntry(
    id: 'the_flood',
    category: QuranIndexCategory.events,
    name: 'The Great Flood',
    description: 'The deluge sent upon the people of Nuh (AS) for rejecting his message.',
    verses: [
      IndexVerseRef(surahNumber: 11, surahNameEnglish: 'Hud', ayahNumberInSurah: 40),
      IndexVerseRef(surahNumber: 54, surahNameEnglish: 'Al-Qamar', ayahNumberInSurah: 11),
    ],
  ),
  IndexEntry(
    id: 'isra_miraj',
    category: QuranIndexCategory.events,
    name: 'Al-Isra wal-Miraj',
    description: "The Prophet's (SAW) night journey from Makkah to Jerusalem and ascension to the heavens.",
    verses: [
      IndexVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 1),
      IndexVerseRef(surahNumber: 53, surahNameEnglish: 'An-Najm', ayahNumberInSurah: 13),
    ],
  ),
  IndexEntry(
    id: 'the_elephant',
    category: QuranIndexCategory.events,
    name: 'The Year of the Elephant',
    description: "Abraha's failed campaign against the Kaaba, repelled by Allah in the Prophet's birth year.",
    verses: [
      IndexVerseRef(surahNumber: 105, surahNameEnglish: 'Al-Fil', ayahNumberInSurah: 1),
    ],
  ),
];
