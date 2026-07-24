import 'package:equatable/equatable.dart';

import '../../../reader/domain/entities/ayah.dart';

class JuzAyah extends Equatable {
  final Ayah ayah;
  final int surahNumber;
  final String surahNameEnglish;

  const JuzAyah({required this.ayah, required this.surahNumber, required this.surahNameEnglish});

  @override
  List<Object?> get props => [ayah, surahNumber, surahNameEnglish];
}
