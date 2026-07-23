import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/quran_index/data/constants/quran_index_data.dart';
import 'package:noor_quran/features/quran_index/data/repositories/quran_index_repository_impl.dart';
import 'package:noor_quran/features/quran_index/domain/entities/index_entry.dart';

void main() {
  const repository = QuranIndexRepositoryImpl();

  test('getEntries returns every bundled entry', () {
    expect(repository.getEntries(), same(kQuranIndexData));
  });

  test('entry ids are unique', () {
    final ids = kQuranIndexData.map((e) => e.id).toSet();
    expect(ids.length, kQuranIndexData.length);
  });

  test('every entry has at least one verse reference', () {
    for (final entry in kQuranIndexData) {
      expect(entry.verses, isNotEmpty, reason: entry.id);
    }
  });

  test('every QuranIndexCategory has at least one entry', () {
    for (final category in QuranIndexCategory.values) {
      expect(repository.getEntriesByCategory(category), isNotEmpty, reason: category.name);
    }
  });

  test('getEntriesByCategory only returns entries in that category', () {
    final prophets = repository.getEntriesByCategory(QuranIndexCategory.prophets);
    expect(prophets.every((e) => e.category == QuranIndexCategory.prophets), isTrue);
  });

  test('getEntryById finds an existing entry', () {
    final entry = repository.getEntryById('musa');
    expect(entry, isNotNull);
    expect(entry!.category, QuranIndexCategory.prophets);
  });

  test('getEntryById returns null for an unknown id', () {
    expect(repository.getEntryById('nonexistent'), isNull);
  });
}
