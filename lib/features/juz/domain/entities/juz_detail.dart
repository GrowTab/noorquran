import 'package:equatable/equatable.dart';

import 'juz_ayah.dart';

/// A Juz's full Ayah text (Arabic + translation), for the Juz reader screen.
class JuzDetail extends Equatable {
  final int juzNumber;
  final List<JuzAyah> ayahs;

  const JuzDetail({required this.juzNumber, required this.ayahs});

  @override
  List<Object?> get props => [juzNumber, ayahs];
}
