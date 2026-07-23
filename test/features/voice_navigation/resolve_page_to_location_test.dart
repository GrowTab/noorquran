import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/voice_navigation/domain/usecases/resolve_page_to_location.dart';

void main() {
  const resolver = ResolvePageToLocation();

  test('page 1 resolves to Juz 1', () {
    expect(resolver.call(1), 1);
  });

  test('page 604 (last page) resolves to Juz 30', () {
    expect(resolver.call(604), 30);
  });

  test('a page in the middle of Juz 15 resolves to Juz 15', () {
    // Juz 15 starts at page 282 and Juz 16 starts at page 302.
    expect(resolver.call(290), 15);
  });

  test('a page exactly at a Juz boundary resolves to the new Juz', () {
    expect(resolver.call(302), 16);
    expect(resolver.call(301), 15);
  });

  test('out-of-range page numbers return null', () {
    expect(resolver.call(0), isNull);
    expect(resolver.call(605), isNull);
    expect(resolver.call(-5), isNull);
  });
}
