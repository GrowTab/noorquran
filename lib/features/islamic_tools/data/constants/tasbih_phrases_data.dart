class TasbihPhrase {
  final String id;
  final String title;
  final String arabicText;
  final String meaning;
  final int defaultTarget;

  const TasbihPhrase({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.meaning,
    this.defaultTarget = 33,
  });
}

const List<TasbihPhrase> kTasbihPhrases = [
  TasbihPhrase(
    id: 'subhanallah',
    title: 'SubhanAllah',
    arabicText: 'سُبْحَانَ اللَّهِ',
    meaning: 'Glory be to Allah',
    defaultTarget: 33,
  ),
  TasbihPhrase(
    id: 'alhamdulillah',
    title: 'Alhamdulillah',
    arabicText: 'الْحَمْدُ لِلَّهِ',
    meaning: 'All praise is due to Allah',
    defaultTarget: 33,
  ),
  TasbihPhrase(
    id: 'allahu_akbar',
    title: 'Allahu Akbar',
    arabicText: 'اللَّهُ أَكْبَرُ',
    meaning: 'Allah is the Greatest',
    defaultTarget: 34,
  ),
  TasbihPhrase(
    id: 'la_ilaha_illallah',
    title: 'La ilaha illallah',
    arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ',
    meaning: 'There is no god but Allah',
    defaultTarget: 100,
  ),
  TasbihPhrase(
    id: 'astaghfirullah',
    title: 'Astaghfirullah',
    arabicText: 'أَسْتَغْفِرُ اللَّهَ',
    meaning: 'I seek forgiveness from Allah',
    defaultTarget: 100,
  ),
];
