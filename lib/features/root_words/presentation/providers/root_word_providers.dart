import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/root_word_di.dart';
import '../../domain/entities/root_word.dart';

final rootWordsProvider = Provider<List<RootWord>>((ref) => ref.watch(getRootWordsProvider).call());

final rootWordByIdProvider = Provider.family<RootWord?, String>((ref, id) {
  return ref.watch(getRootWordByIdProvider).call(id);
});

final rootWordSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredRootWordsProvider = Provider<List<RootWord>>((ref) {
  final query = ref.watch(rootWordSearchQueryProvider).trim().toLowerCase();
  final roots = ref.watch(rootWordsProvider);
  if (query.isEmpty) return roots;
  return roots
      .where((r) =>
          r.rootTransliteration.toLowerCase().contains(query) ||
          r.coreMeaning.toLowerCase().contains(query) ||
          r.rootArabic.contains(query) ||
          r.derivedWords.any((d) => d.transliteration.toLowerCase().contains(query) || d.meaning.toLowerCase().contains(query)))
      .toList();
});
