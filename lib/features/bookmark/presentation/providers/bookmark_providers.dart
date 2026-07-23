import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bookmark_di.dart';
import '../../domain/entities/bookmarked_ayah.dart';

/// Holds the full bookmark list in memory so every screen that cares
/// (Bookmarks tab, Reader, Juz Reader) reacts instantly to a toggle without
/// re-reading Hive on every build.
class BookmarksNotifier extends Notifier<List<BookmarkedAyah>> {
  @override
  List<BookmarkedAyah> build() => ref.watch(getBookmarksProvider).call();

  Future<void> toggle(BookmarkedAyah ayah) async {
    final result = await ref.read(toggleBookmarkProvider).call(ayah);
    result.fold((_) {}, (_) {
      state = ref.read(getBookmarksProvider).call();
    });
  }
}

final bookmarksNotifierProvider = NotifierProvider<BookmarksNotifier, List<BookmarkedAyah>>(BookmarksNotifier.new);

final isBookmarkedProvider = Provider.family<bool, int>((ref, globalAyahNumber) {
  return ref.watch(bookmarksNotifierProvider).any((b) => b.globalAyahNumber == globalAyahNumber);
});
