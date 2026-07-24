import '../../domain/entities/tafsir_source.dart';

class TafsirSourceModel extends TafsirSource {
  const TafsirSourceModel({
    required super.id,
    required super.name,
    required super.authorName,
    required super.languageName,
    required super.slug,
  });

  factory TafsirSourceModel.fromJson(Map<String, dynamic> json) => TafsirSourceModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? 'Unnamed Tafsir',
        authorName: json['author_name'] as String? ?? 'Unknown author',
        languageName: json['language_name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
      );

  factory TafsirSourceModel.fromCacheJson(Map<String, dynamic> json) => TafsirSourceModel(
        id: json['id'] as int,
        name: json['name'] as String,
        authorName: json['authorName'] as String,
        languageName: json['languageName'] as String,
        slug: json['slug'] as String,
      );

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'name': name,
        'authorName': authorName,
        'languageName': languageName,
        'slug': slug,
      };
}
