import '../../../../core/constants/mushaf_page_index.dart';

class ResolvePageToLocation {
  const ResolvePageToLocation();

  int? call(int pageNumber) => MushafPageIndex.juzForPage(pageNumber);
}
