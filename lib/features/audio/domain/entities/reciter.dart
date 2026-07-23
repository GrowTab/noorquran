import 'package:equatable/equatable.dart';

/// A Quran reciter, identified by their AlQuran Cloud/CDN "edition" code
/// (e.g. `ar.alafasy`), used to build per-Ayah audio URLs.
class Reciter extends Equatable {
  final String edition;
  final String name;

  const Reciter({required this.edition, required this.name});

  @override
  List<Object?> get props => [edition, name];
}

/// A small curated set of well-known reciters. AlQuran Cloud's
/// `/edition/format/audio` endpoint lists many more; this static set keeps
/// the picker usable offline and avoids an extra network round-trip on
/// first launch.
const List<Reciter> kAvailableReciters = [
  Reciter(edition: 'ar.alafasy', name: 'Mishary Rashid Al-Afasy'),
  Reciter(edition: 'ar.abdulbasitmurattal', name: 'Abdul Basit (Murattal)'),
  Reciter(edition: 'ar.husary', name: 'Mahmoud Khalil Al-Husary'),
  Reciter(edition: 'ar.minshawi', name: 'Muhammad Siddiq Al-Minshawi'),
  Reciter(edition: 'ar.shaatree', name: 'Abu Bakr Ash-Shaatree'),
];
