import 'package:equatable/equatable.dart';

import 'ayah.dart';

/// A Surah's full metadata plus its ordered list of Ayahs, as rendered on
/// the Reader screen.
class SurahDetail extends Equatable {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;
  final String revelationType;
  final List<Ayah> ayahs;

  const SurahDetail({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslation,
    required this.revelationType,
    required this.ayahs,
  });

  @override
  List<Object?> get props => [number, nameArabic, nameEnglish, nameTranslation, revelationType, ayahs];
}
