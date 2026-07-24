import 'package:equatable/equatable.dart';

/// Tafsir text for one Ayah from one [TafsirSource]. `text` is displayed
/// verbatim, always alongside its source attribution.
class TafsirContent extends Equatable {
  final int resourceId;
  final String resourceName;
  final String authorName;
  final String verseKey;
  final String text;

  const TafsirContent({
    required this.resourceId,
    required this.resourceName,
    required this.authorName,
    required this.verseKey,
    required this.text,
  });

  @override
  List<Object?> get props => [resourceId, resourceName, authorName, verseKey, text];
}
