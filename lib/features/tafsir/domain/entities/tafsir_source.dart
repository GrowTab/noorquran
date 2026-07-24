import 'package:equatable/equatable.dart';

/// A single authentic Tafsir collection (e.g. Ibn Kathir, As-Sa'di,
/// Al-Jalalayn) as published by the Quran.com Content API. The app never
/// generates Tafsir text itself — it only lists and displays whatever
/// authenticated resources the API exposes.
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
