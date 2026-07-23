/// Starting page number (1-604) of each of the 30 Juz in the standard
/// 15-line Madani Mushaf layout. Used only to resolve a spoken page number
/// ("go to page 250") to the Juz that contains it, since the app has no
/// standalone Page feature/entity — the resolved Juz is opened via the
/// existing Juz reader and the caller finds the first Ayah on that page.
class MushafPageIndex {
  const MushafPageIndex._();

  static const int totalPages = 604;

  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, // Juz 1-10
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382, // Juz 11-20
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582, // Juz 21-30
  ];

  /// Returns the Juz number (1-30) that contains [pageNumber], or `null` if
  /// [pageNumber] is outside the valid 1-604 range.
  static int? juzForPage(int pageNumber) {
    if (pageNumber < 1 || pageNumber > totalPages) return null;

    var juzNumber = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (pageNumber >= juzStartPages[i]) {
        juzNumber = i + 1;
      } else {
        break;
      }
    }
    return juzNumber;
  }
}
