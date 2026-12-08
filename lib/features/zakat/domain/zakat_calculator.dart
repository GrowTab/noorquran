/// Zakat calculation. Pure functions, no Flutter.
///
/// Nisab is 87.48 g of gold or 612.36 g of silver (7.5 and 52.5 tola). Zakat
/// is 2.5 percent of net zakatable wealth held for a full lunar year, when it
/// reaches the nisab. Many scholars in South Asia use the silver nisab because
/// it is lower and benefits the poor more; the user can pick either.
const double kGoldNisabGrams = 87.48;
const double kSilverNisabGrams = 612.36;
const double kZakatRate = 0.025;

enum NisabBasis { silver, gold }

class ZakatInput {
  final double cash;
  final double bankSavings;
  final double goldGrams;
  final double silverGrams;
  final double investments;
  final double businessStock;
  final double moneyOwedToYou;
  final double debtsYouOwe;
  final double goldPricePerGram;
  final double silverPricePerGram;
  final NisabBasis basis;

  const ZakatInput({
    this.cash = 0,
    this.bankSavings = 0,
    this.goldGrams = 0,
    this.silverGrams = 0,
    this.investments = 0,
    this.businessStock = 0,
    this.moneyOwedToYou = 0,
    this.debtsYouOwe = 0,
    this.goldPricePerGram = 0,
    this.silverPricePerGram = 0,
    this.basis = NisabBasis.silver,
  });
}

class ZakatResult {
  final double totalAssets;
  final double debts;
  final double netWealth;
  final double nisabValue;
  final bool pricesMissing;
  final bool isDue;
  final double zakatDue;

  const ZakatResult({
    required this.totalAssets,
    required this.debts,
    required this.netWealth,
    required this.nisabValue,
    required this.pricesMissing,
    required this.isDue,
    required this.zakatDue,
  });
}

double _nonNegative(double v) => v.isNaN || v < 0 ? 0 : v;

ZakatResult calculateZakat(ZakatInput i) {
  final gold = _nonNegative(i.goldGrams) * _nonNegative(i.goldPricePerGram);
  final silver = _nonNegative(i.silverGrams) * _nonNegative(i.silverPricePerGram);
  final assets = _nonNegative(i.cash) +
      _nonNegative(i.bankSavings) +
      gold +
      silver +
      _nonNegative(i.investments) +
      _nonNegative(i.businessStock) +
      _nonNegative(i.moneyOwedToYou);
  final debts = _nonNegative(i.debtsYouOwe);
  final net = assets - debts;

  final nisabPrice = i.basis == NisabBasis.silver ? i.silverPricePerGram : i.goldPricePerGram;
  final nisabGrams = i.basis == NisabBasis.silver ? kSilverNisabGrams : kGoldNisabGrams;
  final pricesMissing = _nonNegative(nisabPrice) == 0;
  final nisabValue = pricesMissing ? 0.0 : nisabGrams * nisabPrice;

  final due = !pricesMissing && net >= nisabValue && net > 0;
  return ZakatResult(
    totalAssets: assets,
    debts: debts,
    netWealth: net,
    nisabValue: nisabValue,
    pricesMissing: pricesMissing,
    isDue: due,
    zakatDue: due ? net * kZakatRate : 0,
  );
}
