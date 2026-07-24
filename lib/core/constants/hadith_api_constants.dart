/// Base URLs for the free, no-key, static-JSON `fawazahmed0/hadith-api` CDN
/// (https://github.com/fawazahmed0/hadith-api). All editions are pre-built
/// JSON files served from jsDelivr — no server, no API key, no rate limit
/// beyond the CDN's own. Every hadith collection below is fetched as two
/// editions (Arabic + a translation) that share the same hadith/book
/// numbering, which is what lets [Hadith]/[HadithBook] line up 1:1.
///
/// Edition slugs are intentionally isolated here (and nowhere else) so that
/// if the upstream repository renames/restructures an edition, only this
/// file (plus the model parsing it) needs to change.
class HadithApiConstants {
  const HadithApiConstants._();

  static const String _cdnBase = 'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1';

  /// All available edition identifiers, one JSON file per edition.
  static const String editionsIndex = '$_cdnBase/editions.json';

  /// Minified per-edition hadith payload: `{ metadata: {...}, hadiths: [...] }`.
  static String editionUrl(String editionSlug) => '$_cdnBase/editions/$editionSlug.min.json';

  /// A single hadith within an edition, by 1-based hadith number.
  static String hadithByNumberUrl(String editionSlug, int hadithNumber) =>
      '$_cdnBase/editions/$editionSlug/$hadithNumber.min.json';
}
