import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/recent_activity_entry.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/bookmark_di.dart';
import '../../domain/entities/bookmarked_ayah.dart';

class BookmarksNotifier extends Notifier<List<BookmarkedAyah>> {
  @override
  List<BookmarkedAyah> build() => ref.watch(getBookmarksProvider).call();

  Future<void> toggle(BookmarkedAyah ayah) async {
    final wasBookmarked = state.any((b) => b.globalAyahNumber == ayah.globalAyahNumber);
    final result = await ref.read(toggleBookmarkProvider).call(ayah);
    result.fold((_) {}, (_) {
      state = ref.read(getBookmarksProvider).call();
    });
    if (!wasBookmarked && state.any((b) => b.globalAyahNumber == ayah.globalAyahNumber)) {
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.bookmarked,
            title: 'Bookmarked an Ayah',
            subtitle: '${ayah.surahNameEnglish}, Ayah ${ayah.ayahNumberInSurah}',
            timestamp: DateTime.now(),
          ));
    }
  }
}

final bookmarksNotifierProvider = NotifierProvider<BookmarksNotifier, List<BookmarkedAyah>>(BookmarksNotifier.new);

final isBookmarkedProvider = Provider.family<bool, int>((ref, globalAyahNumber) {
  return ref.watch(bookmarksNotifierProvider).any((b) => b.globalAyahNumber == globalAyahNumber);
});
