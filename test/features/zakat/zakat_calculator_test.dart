import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/zakat/domain/zakat_calculator.dart';

void main() {
  test('below nisab means no zakat', () {
    final r = calculateZakat(const ZakatInput(cash: 1000, silverPricePerGram: 10));
    expect(r.isDue, isFalse);
    expect(r.zakatDue, 0);
  });

  test('at or above silver nisab pays 2.5 percent of net wealth', () {
    final r = calculateZakat(const ZakatInput(cash: 10000, debtsYouOwe: 2000, silverPricePerGram: 10));
    expect(r.netWealth, 8000);
    expect(r.isDue, isTrue);
    expect(r.zakatDue, closeTo(200, 0.0001));
  });

  test('gold holdings are valued by weight against the gold nisab', () {
    final r = calculateZakat(const ZakatInput(goldGrams: 100, goldPricePerGram: 100, basis: NisabBasis.gold));
    expect(r.totalAssets, 10000);
    expect(r.nisabValue, closeTo(8748, 0.001));
    expect(r.isDue, isTrue);
  });

  test('missing price is reported and nothing is due', () {
    final r = calculateZakat(const ZakatInput(cash: 1000000));
    expect(r.pricesMissing, isTrue);
    expect(r.isDue, isFalse);
  });

  test('negative values are ignored', () {
    final r = calculateZakat(const ZakatInput(cash: -50, silverPricePerGram: 1));
    expect(r.totalAssets, 0);
  });
}
