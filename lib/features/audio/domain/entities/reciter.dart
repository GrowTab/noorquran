import 'package:equatable/equatable.dart';

class Reciter extends Equatable {
  final String edition;
  final String name;

  const Reciter({required this.edition, required this.name});

  @override
  List<Object?> get props => [edition, name];
}

const List<Reciter> kAvailableReciters = [
  Reciter(edition: 'ar.alafasy', name: 'Mishary Rashid Al-Afasy'),
  Reciter(edition: 'ar.abdulbasitmurattal', name: 'Abdul Basit (Murattal)'),
  Reciter(edition: 'ar.husary', name: 'Mahmoud Khalil Al-Husary'),
  Reciter(edition: 'ar.minshawi', name: 'Muhammad Siddiq Al-Minshawi'),
  Reciter(edition: 'ar.shaatree', name: 'Abu Bakr Ash-Shaatree'),
];
