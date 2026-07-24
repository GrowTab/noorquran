import 'package:equatable/equatable.dart';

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
