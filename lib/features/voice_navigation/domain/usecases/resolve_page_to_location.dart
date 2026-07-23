import '../../../../core/constants/mushaf_page_index.dart';

/// Resolves a spoken page number to the Juz that contains it, since there's
/// no standalone Page feature/route in the app. The caller opens that Juz
/// via the existing Juz reader and scrolls to the first Ayah whose
/// `Ayah.page` matches [pageNumber] once `JuzDetail` loads.
class ResolvePageToLocation {
  const ResolvePageToLocation();

  /// Returns the Juz number (1-30) containing [pageNumber], or `null` if
  /// [pageNumber] is outside the valid 1-604 page range.
  int? call(int pageNumber) => MushafPageIndex.juzForPage(pageNumber);
}
