
class HadithApiConstants {
  const HadithApiConstants._();

  static const String _cdnBase = 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1';

  static const String editionsIndex = '$_cdnBase/editions.json';

  static String editionUrl(String editionSlug) => '$_cdnBase/editions/$editionSlug.min.json';

  static String hadithByNumberUrl(String editionSlug, int hadithNumber) =>
      '$_cdnBase/editions/$editionSlug/$hadithNumber.min.json';
}
