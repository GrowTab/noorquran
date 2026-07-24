import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/recent_activity_entry.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/hadith_di.dart';
import '../../domain/entities/hadith.dart';
import '../../domain/entities/hadith_book.dart';
import '../../domain/entities/hadith_chapter.dart';
import '../../domain/entities/hadith_collection.dart';

/// The 10 curated collections; static, no network needed to list them.
final hadithCollectionsProvider = Provider<List<HadithCollection>>((ref) => ref.watch(getCollectionsProvider).call());

/// The collection most recently opened (any entry point), for the Library
/// dashboard's "recently opened" summary.
final lastOpenedHadithCollectionProvider = Provider<HadithCollection?>((ref) {
  final raw = ref.watch(hadithLocalDataSourceProvider).getLastOpenedCollection();
  final id = raw?['collectionId'] as String?;
  return id == null ? null : findHadithCollection(id);
});

final hadithBooksProvider = FutureProvider.family<List<HadithBook>, String>((ref, collectionId) async {
  await ref.read(hadithLocalDataSourceProvider).setLastOpenedCollection(collectionId);
  final result = await ref.watch(getBooksProvider).call(collectionId);
  return result.fold((failure) => throw failure, (books) => books);
});

final hadithChaptersProvider =
    FutureProvider.family<List<HadithChapter>, ({String collectionId, int bookNumber})>((ref, args) async {
  final result = await ref.watch(getChaptersProvider).call(args.collectionId, args.bookNumber);
  return result.fold((failure) => throw failure, (chapters) => chapters);
});

final hadithsInBookProvider =
    FutureProvider.family<List<Hadith>, ({String collectionId, int? bookNumber})>((ref, args) async {
  final result = await ref.watch(getHadithsProvider).call(args.collectionId, bookNumber: args.bookNumber);
  return result.fold((failure) => throw failure, (hadiths) => hadiths);
});

final hadithByIdProvider =
    FutureProvider.family<Hadith, ({String collectionId, int hadithNumber})>((ref, args) async {
  final result = await ref.watch(getHadithByIdProvider).call(args.collectionId, args.hadithNumber);
  return result.fold((failure) => throw failure, (hadith) => hadith);
});

final hadithSearchResultsProvider =
    FutureProvider.family<List<Hadith>, ({String collectionId, String query})>((ref, args) async {
  final result = await ref.watch(searchHadithsProvider).call(args.collectionId, args.query);
  return result.fold((failure) => throw failure, (hadiths) => hadiths);
});

/// Bookmark/favorite/notes state for a single hadith — a small
/// self-contained notifier per `collectionId:hadithNumber` since the
/// underlying storage is a lightweight Hive box (see [HadithLocalDataSource]),
/// not a full repository-mediated flow.
class HadithInteractionState {
  final bool isBookmarked;
  final bool isFavorite;
  final String? note;

  const HadithInteractionState({required this.isBookmarked, required this.isFavorite, this.note});

  HadithInteractionState copyWith({bool? isBookmarked, bool? isFavorite, String? note}) => HadithInteractionState(
        isBookmarked: isBookmarked ?? this.isBookmarked,
        isFavorite: isFavorite ?? this.isFavorite,
        note: note ?? this.note,
      );
}

class HadithInteractionNotifier extends FamilyNotifier<HadithInteractionState, ({String collectionId, int hadithNumber})> {
  @override
  HadithInteractionState build(({String collectionId, int hadithNumber}) arg) {
    final local = ref.watch(hadithLocalDataSourceProvider);
    return HadithInteractionState(
      isBookmarked: local.isBookmarked(arg.collectionId, arg.hadithNumber),
      isFavorite: local.isFavorite(arg.collectionId, arg.hadithNumber),
      note: local.getNote(arg.collectionId, arg.hadithNumber),
    );
  }

  Future<void> toggleBookmark() async {
    final local = ref.read(hadithLocalDataSourceProvider);
    await local.toggleBookmark(arg.collectionId, arg.hadithNumber);
    final isBookmarked = local.isBookmarked(arg.collectionId, arg.hadithNumber);
    state = state.copyWith(isBookmarked: isBookmarked);
    if (isBookmarked) {
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.bookmarked,
            title: 'Bookmarked a Hadith',
            subtitle: '${findHadithCollection(arg.collectionId)?.name ?? arg.collectionId}, Hadith ${arg.hadithNumber}',
            timestamp: DateTime.now(),
          ));
    }
  }

  Future<void> toggleFavorite() async {
    final local = ref.read(hadithLocalDataSourceProvider);
    await local.toggleFavorite(arg.collectionId, arg.hadithNumber);
    final isFavorite = local.isFavorite(arg.collectionId, arg.hadithNumber);
    state = state.copyWith(isFavorite: isFavorite);
    if (isFavorite) {
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.favorited,
            title: 'Favorited a Hadith',
            subtitle: '${findHadithCollection(arg.collectionId)?.name ?? arg.collectionId}, Hadith ${arg.hadithNumber}',
            timestamp: DateTime.now(),
          ));
    }
  }

  Future<void> saveNote(String note) async {
    final local = ref.read(hadithLocalDataSourceProvider);
    await local.setNote(arg.collectionId, arg.hadithNumber, note);
    state = state.copyWith(note: note);
  }
}

final hadithInteractionProvider = NotifierProvider.family<HadithInteractionNotifier, HadithInteractionState,
    ({String collectionId, int hadithNumber})>(HadithInteractionNotifier.new);

/// Downloaded-collection ids, refreshed after a download/delete completes.
final hadithDownloadedCollectionsProvider = StateProvider<List<String>>((ref) {
  return ref.watch(hadithRepositoryProvider).getDownloadedCollectionIds();
});

class HadithDownloadNotifier extends FamilyNotifier<double?, String> {
  @override
  double? build(String collectionId) => null;

  Future<void> download() async {
    final repo = ref.read(hadithRepositoryProvider);
    state = 0.0;
    final result = await repo.downloadCollection(arg, onProgress: (p) => state = p);
    state = null;
    result.fold((failure) => throw failure, (_) {});
    if (result.isRight()) {
      ref.read(hadithDownloadedCollectionsProvider.notifier).state = repo.getDownloadedCollectionIds();
      await ref.read(recentActivityProvider.notifier).log(RecentActivityEntry(
            type: RecentActivityType.downloaded,
            title: 'Downloaded a Hadith Collection',
            subtitle: findHadithCollection(arg)?.name ?? arg,
            timestamp: DateTime.now(),
          ));
    }
  }

  Future<void> delete() async {
    final repo = ref.read(hadithRepositoryProvider);
    await repo.deleteDownloadedCollection(arg);
    ref.read(hadithDownloadedCollectionsProvider.notifier).state = repo.getDownloadedCollectionIds();
  }
}

final hadithDownloadProvider =
    NotifierProvider.family<HadithDownloadNotifier, double?, String>(HadithDownloadNotifier.new);

/// Local search query text, scoped per collection screen instance.
final hadithSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');
