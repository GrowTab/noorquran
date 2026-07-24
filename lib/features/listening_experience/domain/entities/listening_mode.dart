/// The playback sequence applied to every Ayah in a listening session.
/// Each mode determines what plays (Arabic recitation, spoken translation,
/// silence, reflection) and in what order before advancing to the next Ayah.
enum ListeningMode {
  quranOnly,
  translationOnly,
  quranToTranslation,
  translationToQuran,
  learning,
  repeatLearning,
  reflection;

  String get title => switch (this) {
        ListeningMode.quranOnly => 'Quran Only',
        ListeningMode.translationOnly => 'Translation Only',
        ListeningMode.quranToTranslation => 'Quran → Translation',
        ListeningMode.translationToQuran => 'Translation → Quran',
        ListeningMode.learning => 'Learning Mode',
        ListeningMode.repeatLearning => 'Repeat Learning Mode',
        ListeningMode.reflection => 'Reflection Mode',
      };

  String get description => switch (this) {
        ListeningMode.quranOnly => 'Arabic recitation only.',
        ListeningMode.translationOnly => 'Spoken translation only.',
        ListeningMode.quranToTranslation => 'Arabic, then translation, then the next Ayah.',
        ListeningMode.translationToQuran => 'Translation, then Arabic, then the next Ayah.',
        ListeningMode.learning => 'Arabic, translation, then a pause before the next Ayah.',
        ListeningMode.repeatLearning => 'Arabic twice, translation, then a pause — built for memorization.',
        ListeningMode.reflection => 'Arabic, translation, then a moment to reflect before continuing.',
      };

  bool get playsArabic => this != ListeningMode.translationOnly;

  bool get playsTranslation => this != ListeningMode.quranOnly;
}
