/// AlAdhan `school` query param — affects the Asr calculation.
enum Madhab {
  shafi(0, 'Shafi\' (Standard)'),
  hanafi(1, 'Hanafi');

  final int apiValue;
  final String label;

  const Madhab(this.apiValue, this.label);

  static Madhab fromApiValue(int value) => value == 1 ? Madhab.hanafi : Madhab.shafi;
}
