import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/dua_moments/data/dua_moments_data.dart';
import 'package:noor_quran/features/dua_moments/domain/dua_moment.dart';

void main() {
  test('every suggested id exists in the data', () {
    final ids = kDuaMoments.map((m) => m.id).toSet();
    for (final hour in [3, 6, 12, 15, 19, 22]) {
      for (final day in [DateTime(2026, 12, 9), DateTime(2026, 12, 11)]) {
        final suggestions = suggestMomentIds(DateTime(day.year, day.month, day.day, hour));
        expect(suggestions, isNotEmpty);
        expect(suggestions.every(ids.contains), isTrue);
      }
    }
  });

  test('Friday is suggested on Friday and moment ids are unique', () {
    expect(suggestMomentIds(DateTime(2026, 12, 11, 12)), contains('friday'));
    expect(kDuaMoments.map((m) => m.id).toSet().length, kDuaMoments.length);
  });

  test('each dua has Arabic, translation and a reference', () {
    for (final m in kDuaMoments) {
      for (final d in m.duas) {
        expect(d.arabic.isNotEmpty && d.english.isNotEmpty && d.urdu.isNotEmpty && d.reference.isNotEmpty, isTrue);
      }
    }
  });
}
