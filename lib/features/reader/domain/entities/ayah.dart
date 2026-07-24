import 'package:equatable/equatable.dart';

class Ayah extends Equatable {
  final int globalNumber;
  final int numberInSurah;
  final String arabicText;
  final String translationText;
  final int page;
  final int juz;

  const Ayah({
    required this.globalNumber,
    required this.numberInSurah,
    required this.arabicText,
    required this.translationText,
    required this.page,
    required this.juz,
  });

  @override
  List<Object?> get props => [globalNumber, numberInSurah, arabicText, translationText, page, juz];
}
