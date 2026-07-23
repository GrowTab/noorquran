import 'package:equatable/equatable.dart';

/// A Surah whose name or number matched the search query directly (computed
/// locally from the static Surah metadata table — no network needed),
/// surfaced above the full-text Ayah matches so users can jump straight to
/// a Surah by typing its name or number.
class SurahQuickMatch extends Equatable {
  final int number;
  final String nameEnglish;

  const SurahQuickMatch({required this.number, required this.nameEnglish});

  @override
  List<Object?> get props => [number, nameEnglish];
}
