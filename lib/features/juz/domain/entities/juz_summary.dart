import 'package:equatable/equatable.dart';

/// One of the 30 Juz (para), with its starting and ending position
/// expressed as Surah name + Ayah number for display on the Juz list.
class JuzSummary extends Equatable {
  final int number;
  final String startSurahName;
  final int startAyahNumber;
  final String endSurahName;
  final int endAyahNumber;

  const JuzSummary({
    required this.number,
    required this.startSurahName,
    required this.startAyahNumber,
    required this.endSurahName,
    required this.endAyahNumber,
  });

  @override
  List<Object?> get props => [number, startSurahName, startAyahNumber, endSurahName, endAyahNumber];
}
