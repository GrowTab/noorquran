class Dua {
  final String arabic;
  final String transliteration;
  final String english;
  final String urdu;
  final String reference;
  final int repeat;

  const Dua({
    required this.arabic,
    required this.transliteration,
    required this.english,
    required this.urdu,
    required this.reference,
    this.repeat = 1,
  });
}

class DuaMoment {
  final String id;
  final String titleEn;
  final String titleUr;
  final List<Dua> duas;

  const DuaMoment({
    required this.id,
    required this.titleEn,
    required this.titleUr,
    required this.duas,
  });

  String title(bool urdu) => urdu ? titleUr : titleEn;
}

/// Moments to suggest right now, from the time of day and the weekday.
/// Always returns at least one id, most relevant first.
List<String> suggestMomentIds(DateTime now) {
  final ids = <String>[];
  final h = now.hour;
  if (h >= 4 && h < 9) ids.add('waking');
  if (h >= 11 && h < 17 && now.weekday == DateTime.friday) ids.add('friday');
  if (now.weekday == DateTime.friday && !ids.contains('friday')) ids.add('friday');
  if (h >= 11 && h < 14 || h >= 18 && h < 21) ids.add('eating');
  if (h >= 21 || h < 4) ids.add('sleep');
  ids.add('after_prayer');
  ids.add('anxious');
  return ids.toSet().toList();
}
