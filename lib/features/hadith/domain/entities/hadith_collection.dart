import 'package:equatable/equatable.dart';

/// One Hadith collection (e.g. Sahih al-Bukhari). `totalHadiths`/`totalBooks`
/// are approximate/well-known figures used for display before the live
/// edition metadata is fetched; once fetched, the API's own `metadata.length`
/// is authoritative and callers should prefer that over these seed values.
class HadithCollection extends Equatable {
  final String id;
  final String name;
  final String arabicName;
  final int totalHadiths;
  final int totalBooks;

  /// Edition slug for the Arabic text, e.g. `ara-bukhari`.
  final String arabicEditionSlug;

  /// Edition slug for the English translation, e.g. `eng-bukhari`.
  final String translationEditionSlug;

  const HadithCollection({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.totalHadiths,
    required this.totalBooks,
    required this.arabicEditionSlug,
    required this.translationEditionSlug,
  });

  @override
  List<Object?> get props => [id, name, arabicName, totalHadiths, totalBooks, arabicEditionSlug, translationEditionSlug];
}

/// The 10 collections requested, sourced from the `fawazahmed0/hadith-api`
/// CDN. Adding another collection later requires only a new entry here plus
/// (if the naming scheme differs) a small tweak to the model's edition-slug
/// resolution — no other code changes.
const List<HadithCollection> kAvailableHadithCollections = [
  HadithCollection(
    id: 'bukhari',
    name: "Sahih al-Bukhari",
    arabicName: 'صحيح البخاري',
    totalHadiths: 7563,
    totalBooks: 97,
    arabicEditionSlug: 'ara-bukhari',
    translationEditionSlug: 'eng-bukhari',
  ),
  HadithCollection(
    id: 'muslim',
    name: 'Sahih Muslim',
    arabicName: 'صحيح مسلم',
    totalHadiths: 7500,
    totalBooks: 56,
    arabicEditionSlug: 'ara-muslim',
    translationEditionSlug: 'eng-muslim',
  ),
  HadithCollection(
    id: 'abudawud',
    name: 'Sunan Abu Dawood',
    arabicName: 'سنن أبي داود',
    totalHadiths: 5274,
    totalBooks: 43,
    arabicEditionSlug: 'ara-abudawud',
    translationEditionSlug: 'eng-abudawud',
  ),
  HadithCollection(
    id: 'tirmidhi',
    name: "Jami' at-Tirmidhi",
    arabicName: 'جامع الترمذي',
    totalHadiths: 3956,
    totalBooks: 49,
    arabicEditionSlug: 'ara-tirmidhi',
    translationEditionSlug: 'eng-tirmidhi',
  ),
  HadithCollection(
    id: 'nasai',
    name: "Sunan an-Nasa'i",
    arabicName: 'سنن النسائي',
    totalHadiths: 5761,
    totalBooks: 51,
    arabicEditionSlug: 'ara-nasai',
    translationEditionSlug: 'eng-nasai',
  ),
  HadithCollection(
    id: 'ibnmajah',
    name: 'Sunan Ibn Majah',
    arabicName: 'سنن ابن ماجه',
    totalHadiths: 4341,
    totalBooks: 37,
    arabicEditionSlug: 'ara-ibnmajah',
    translationEditionSlug: 'eng-ibnmajah',
  ),
  HadithCollection(
    id: 'malik',
    name: 'Muwatta Imam Malik',
    arabicName: 'موطأ الإمام مالك',
    totalHadiths: 1859,
    totalBooks: 61,
    arabicEditionSlug: 'ara-malik',
    translationEditionSlug: 'eng-malik',
  ),
  HadithCollection(
    id: 'riyadussalihin',
    name: 'Riyad as-Salihin',
    arabicName: 'رياض الصالحين',
    totalHadiths: 1896,
    totalBooks: 19,
    arabicEditionSlug: 'ara-riyadussalihin',
    translationEditionSlug: 'eng-riyadussalihin',
  ),
  HadithCollection(
    id: 'adab',
    name: 'Al-Adab Al-Mufrad',
    arabicName: 'الأدب المفرد',
    totalHadiths: 1322,
    totalBooks: 57,
    arabicEditionSlug: 'ara-adab',
    translationEditionSlug: 'eng-adab',
  ),
  HadithCollection(
    id: 'nawawi40',
    name: '40 Hadith An-Nawawi',
    arabicName: 'الأربعون النووية',
    totalHadiths: 42,
    totalBooks: 1,
    arabicEditionSlug: 'ara-nawawi40',
    translationEditionSlug: 'eng-nawawi40',
  ),
];

HadithCollection? findHadithCollection(String id) {
  for (final c in kAvailableHadithCollections) {
    if (c.id == id) return c;
  }
  return null;
}
