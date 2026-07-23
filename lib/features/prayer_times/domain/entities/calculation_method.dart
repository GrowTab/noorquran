/// AlAdhan `method` query param. See https://aladhan.com/calculation-methods
enum CalculationMethod {
  jafari(0, 'Shia Ithna-Ashari'),
  karachi(1, 'University of Islamic Sciences, Karachi'),
  isna(2, 'Islamic Society of North America (ISNA)'),
  mwl(3, 'Muslim World League'),
  makkah(4, 'Umm Al-Qura University, Makkah'),
  egyptian(5, 'Egyptian General Authority of Survey'),
  tehran(7, 'Institute of Geophysics, University of Tehran'),
  gulf(8, 'Gulf Region'),
  kuwait(9, 'Kuwait'),
  qatar(10, 'Qatar'),
  singapore(11, 'Majlis Ugama Islam Singapura'),
  france(12, 'Union Organization Islamic de France'),
  turkey(13, 'Diyanet İşleri Başkanlığı, Turkey'),
  russia(14, 'Spiritual Administration of Muslims of Russia'),
  moonsightingCommittee(15, 'Moonsighting Committee Worldwide'),
  dubai(16, 'Dubai'),
  malaysia(17, 'Jabatan Kemajuan Islam Malaysia (JAKIM)');

  final int apiValue;
  final String label;

  const CalculationMethod(this.apiValue, this.label);

  static CalculationMethod fromApiValue(int value) =>
      CalculationMethod.values.firstWhere((m) => m.apiValue == value, orElse: () => CalculationMethod.mwl);
}
