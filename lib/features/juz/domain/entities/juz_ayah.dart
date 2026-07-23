import 'package:equatable/equatable.dart';

import '../../../reader/domain/entities/ayah.dart';

/// An Ayah within a Juz, additionally tagged with which Surah it belongs to
/// since a Juz spans multiple Surahs. Wraps the Reader feature's [Ayah]
/// value object rather than duplicating its fields — Ayah is a plain,
/// immutable value type shared across any feature that renders Quran text.
class JuzAyah extends Equatable {
  final Ayah ayah;
  final int surahNumber;
  final String surahNameEnglish;

  const JuzAyah({required this.ayah, required this.surahNumber, required this.surahNameEnglish});

  @override
  List<Object?> get props => [ayah, surahNumber, surahNameEnglish];
}
