import 'package:equatable/equatable.dart';

class TafsirSource extends Equatable {
  final int id;
  final String name;
  final String authorName;
  final String languageName;
  final String slug;

  const TafsirSource({
    required this.id,
    required this.name,
    required this.authorName,
    required this.languageName,
    required this.slug,
  });

  @override
  List<Object?> get props => [id, name, authorName, languageName, slug];
}
