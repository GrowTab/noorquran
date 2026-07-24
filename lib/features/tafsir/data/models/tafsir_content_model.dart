import '../../domain/entities/tafsir_content.dart';

class TafsirContentModel extends TafsirContent {
  const TafsirContentModel({
    required super.resourceId,
    required super.resourceName,
    required super.authorName,
    required super.verseKey,
    required super.text,
  });

  factory TafsirContentModel.fromJson(Map<String, dynamic> json, {required String verseKey}) {
    final tafsir = (json['tafsir'] as Map<String, dynamic>?) ??
        ((json['tafsirs'] as List<dynamic>?)?.first as Map<String, dynamic>?) ??
        json;
    return TafsirContentModel(
      resourceId: tafsir['resource_id'] as int? ?? 0,
      resourceName: tafsir['resource_name'] as String? ?? 'Tafsir',
      authorName: tafsir['author_name'] as String? ?? '',
      verseKey: verseKey,
      text: _stripHtml(tafsir['text'] as String? ?? ''),
    );
  }

  static String _stripHtml(String html) =>
      html.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&').replaceAll('&nbsp;', ' ').trim();

  factory TafsirContentModel.fromCacheJson(Map<String, dynamic> json) => TafsirContentModel(
        resourceId: json['resourceId'] as int,
        resourceName: json['resourceName'] as String,
        authorName: json['authorName'] as String,
        verseKey: json['verseKey'] as String,
        text: json['text'] as String,
      );

  Map<String, dynamic> toCacheJson() => {
        'resourceId': resourceId,
        'resourceName': resourceName,
        'authorName': authorName,
        'verseKey': verseKey,
        'text': text,
      };
}
