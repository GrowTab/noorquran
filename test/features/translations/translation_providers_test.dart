import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/translations/domain/entities/translation_edition.dart';
import 'package:noor_quran/features/translations/presentation/providers/translation_providers.dart';

void main() {
  test('offers exactly one edition each for English, Urdu, and Arabic', () {
    final languages = kAvailableTranslations.map((t) => t.language).toSet();

    expect(languages, {'English', 'Urdu', 'Arabic'});
    expect(kAvailableTranslations.length, 3);
  });

  test('translationByIdentifier finds an existing edition', () {
    final edition = translationByIdentifier('ur.jalandhry');

    expect(edition.language, 'Urdu');
  });

  test('translationByIdentifier falls back to the first edition when unknown', () {
    final edition = translationByIdentifier('nonexistent');

    expect(edition, kAvailableTranslations.first);
  });
}
