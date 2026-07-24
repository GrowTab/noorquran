import 'package:equatable/equatable.dart';

class SurahQuickMatch extends Equatable {
  final int number;
  final String nameEnglish;

  const SurahQuickMatch({required this.number, required this.nameEnglish});

  @override
  List<Object?> get props => [number, nameEnglish];
}
