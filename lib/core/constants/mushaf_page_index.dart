
class MushafPageIndex {
  const MushafPageIndex._();

  static const int totalPages = 604;

  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, // Juz 1-10
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382, // Juz 11-20
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582, // Juz 21-30
  ];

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
