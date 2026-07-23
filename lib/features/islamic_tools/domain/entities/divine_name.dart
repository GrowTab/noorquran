import 'package:equatable/equatable.dart';

/// One of the 99 Names of Allah (Asma-ul-Husna).
class DivineName extends Equatable {
  final int number;
  final String arabic;
  final String transliteration;
  final String meaning;

  const DivineName({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
  });

  @override
  List<Object?> get props => [number, arabic, transliteration, meaning];
}
