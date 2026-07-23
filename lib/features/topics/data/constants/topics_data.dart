import '../../domain/entities/topic.dart';

/// A curated Islamic Topic Explorer: well-known topics with a handful of
/// representative verse references each, bundled as static reference data.
const List<Topic> kTopicsData = [
  Topic(
    id: 'patience',
    name: 'Patience',
    description: 'Sabr — enduring hardship with trust in Allah.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 153),
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 155),
      TopicVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 200),
      TopicVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 10),
    ],
  ),
  Topic(
    id: 'prayer',
    name: 'Prayer',
    description: 'Salah — the second pillar of Islam.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 43),
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 238),
      TopicVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 14),
      TopicVerseRef(surahNumber: 29, surahNameEnglish: 'Al-Ankaboot', ayahNumberInSurah: 45),
    ],
  ),
  Topic(
    id: 'mercy',
    name: 'Mercy',
    description: "Allah's Rahma towards His creation.",
    verses: [
      TopicVerseRef(surahNumber: 6, surahNameEnglish: "Al-An'aam", ayahNumberInSurah: 54),
      TopicVerseRef(surahNumber: 7, surahNameEnglish: "Al-A'raaf", ayahNumberInSurah: 156),
      TopicVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 53),
      TopicVerseRef(surahNumber: 21, surahNameEnglish: 'Al-Anbiyaa', ayahNumberInSurah: 107),
    ],
  ),
  Topic(
    id: 'charity',
    name: 'Charity',
    description: 'Zakat and Sadaqah — giving for the sake of Allah.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 261),
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 274),
      TopicVerseRef(surahNumber: 9, surahNameEnglish: 'At-Tawba', ayahNumberInSurah: 60),
      TopicVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 92),
    ],
  ),
  Topic(
    id: 'family',
    name: 'Family',
    description: 'Kinship ties and the household.',
    verses: [
      TopicVerseRef(surahNumber: 4, surahNameEnglish: 'An-Nisaa', ayahNumberInSurah: 1),
      TopicVerseRef(surahNumber: 25, surahNameEnglish: 'Al-Furqaan', ayahNumberInSurah: 74),
      TopicVerseRef(surahNumber: 66, surahNameEnglish: 'At-Tahrim', ayahNumberInSurah: 6),
    ],
  ),
  Topic(
    id: 'parents',
    name: 'Parents',
    description: 'Honoring and caring for one\'s mother and father.',
    verses: [
      TopicVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 23),
      TopicVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 24),
      TopicVerseRef(surahNumber: 31, surahNameEnglish: 'Luqman', ayahNumberInSurah: 14),
      TopicVerseRef(surahNumber: 46, surahNameEnglish: 'Al-Ahqaf', ayahNumberInSurah: 15),
    ],
  ),
  Topic(
    id: 'children',
    name: 'Children',
    description: 'Raising and providing for children.',
    verses: [
      TopicVerseRef(surahNumber: 17, surahNameEnglish: 'Al-Israa', ayahNumberInSurah: 31),
      TopicVerseRef(surahNumber: 18, surahNameEnglish: 'Al-Kahf', ayahNumberInSurah: 46),
      TopicVerseRef(surahNumber: 31, surahNameEnglish: 'Luqman', ayahNumberInSurah: 13),
    ],
  ),
  Topic(
    id: 'marriage',
    name: 'Marriage',
    description: 'The bond between spouses.',
    verses: [
      TopicVerseRef(surahNumber: 30, surahNameEnglish: 'Ar-Room', ayahNumberInSurah: 21),
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 187),
      TopicVerseRef(surahNumber: 4, surahNameEnglish: 'An-Nisaa', ayahNumberInSurah: 19),
    ],
  ),
  Topic(
    id: 'faith',
    name: 'Faith',
    description: 'Iman — belief in Allah, the unseen, and the Hereafter.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 3),
      TopicVerseRef(surahNumber: 8, surahNameEnglish: 'Al-Anfaal', ayahNumberInSurah: 2),
      TopicVerseRef(surahNumber: 49, surahNameEnglish: 'Al-Hujuraat', ayahNumberInSurah: 15),
    ],
  ),
  Topic(
    id: 'knowledge',
    name: 'Knowledge',
    description: "Ilm — seeking and valuing knowledge.",
    verses: [
      TopicVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 114),
      TopicVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 9),
      TopicVerseRef(surahNumber: 58, surahNameEnglish: 'Al-Mujaadila', ayahNumberInSurah: 11),
      TopicVerseRef(surahNumber: 96, surahNameEnglish: 'Al-Alaq', ayahNumberInSurah: 1),
    ],
  ),
  Topic(
    id: 'repentance',
    name: 'Repentance',
    description: 'Tawbah — turning back to Allah.',
    verses: [
      TopicVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 53),
      TopicVerseRef(surahNumber: 66, surahNameEnglish: 'At-Tahrim', ayahNumberInSurah: 8),
      TopicVerseRef(surahNumber: 4, surahNameEnglish: 'An-Nisaa', ayahNumberInSurah: 17),
    ],
  ),
  Topic(
    id: 'hope',
    name: 'Hope',
    description: "Raja — never despairing of Allah's mercy.",
    verses: [
      TopicVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 53),
      TopicVerseRef(surahNumber: 12, surahNameEnglish: 'Yusuf', ayahNumberInSurah: 87),
      TopicVerseRef(surahNumber: 94, surahNameEnglish: 'Ash-Sharh', ayahNumberInSurah: 5),
    ],
  ),
  Topic(
    id: 'fear',
    name: 'Fear of Allah',
    description: 'Taqwa — God-consciousness.',
    verses: [
      TopicVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 102),
      TopicVerseRef(surahNumber: 65, surahNameEnglish: 'At-Talaaq', ayahNumberInSurah: 2),
      TopicVerseRef(surahNumber: 65, surahNameEnglish: 'At-Talaaq', ayahNumberInSurah: 3),
    ],
  ),
  Topic(
    id: 'paradise',
    name: 'Paradise',
    description: 'Jannah — the eternal reward.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 25),
      TopicVerseRef(surahNumber: 13, surahNameEnglish: "Ar-Ra'd", ayahNumberInSurah: 35),
      TopicVerseRef(surahNumber: 32, surahNameEnglish: 'As-Sajda', ayahNumberInSurah: 17),
    ],
  ),
  Topic(
    id: 'hell',
    name: 'Hell',
    description: 'Jahannam — the warning of punishment.',
    verses: [
      TopicVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 24),
      TopicVerseRef(surahNumber: 66, surahNameEnglish: 'At-Tahrim', ayahNumberInSurah: 6),
      TopicVerseRef(surahNumber: 4, surahNameEnglish: 'An-Nisaa', ayahNumberInSurah: 56),
    ],
  ),
];
