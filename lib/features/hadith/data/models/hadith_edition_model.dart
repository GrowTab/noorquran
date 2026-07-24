/// Raw parse of one `fawazahmed0/hadith-api` edition JSON file
/// (`editions/<slug>.min.json`): `{ metadata: {...}, hadiths: [...] }`.
/// Kept separate from the domain-facing [HadithModel] so any upstream
/// JSON-shape changes are absorbed entirely in this file.
class HadithEditionModel {
  final String editionId;
  final int length;

  /// Book/section number -> section name.
  final Map<int, String> sections;

  /// Book/section number -> first/last hadith number in that section.
  final Map<int, ({int first, int last})> sectionDetails;

  final List<HadithEditionEntryModel> hadiths;

  const HadithEditionModel({
    required this.editionId,
    required this.length,
    required this.sections,
    required this.sectionDetails,
    required this.hadiths,
  });

  factory HadithEditionModel.fromJson(Map<String, dynamic> json) {
    final metadata = (json['metadata'] as Map<String, dynamic>?) ?? const {};
    final rawSections = (metadata['sections'] as Map<String, dynamic>?) ?? const {};
    final rawSectionDetails = (metadata['section_details'] as Map<String, dynamic>?) ?? const {};
    final rawHadiths = (json['hadiths'] as List<dynamic>?) ?? const [];

    final sections = <int, String>{};
    rawSections.forEach((key, value) {
      final n = int.tryParse(key);
      if (n != null && value is String && value.trim().isNotEmpty) sections[n] = value;
    });

    final sectionDetails = <int, ({int first, int last})>{};
    rawSectionDetails.forEach((key, value) {
      final n = int.tryParse(key);
      if (n == null || value is! Map) return;
      final first = (value['hadithnumber_first'] as num?)?.toInt();
      final last = (value['hadithnumber_last'] as num?)?.toInt();
      if (first != null && last != null) sectionDetails[n] = (first: first, last: last);
    });

    return HadithEditionModel(
      editionId: metadata['id'] as String? ?? '',
      length: (metadata['length'] as num?)?.toInt() ?? rawHadiths.length,
      sections: sections,
      sectionDetails: sectionDetails,
      hadiths: rawHadiths
          .whereType<Map<String, dynamic>>()
          .map(HadithEditionEntryModel.fromJson)
          .toList(),
    );
  }

  /// Resolves which book number a given hadith number belongs to, using
  /// `section_details` ranges; falls back to book 1 if the ranges don't
  /// cover it (some editions leave gaps for front-matter).
  int bookNumberFor(int hadithNumber) {
    for (final entry in sectionDetails.entries) {
      if (hadithNumber >= entry.value.first && hadithNumber <= entry.value.last) return entry.key;
    }
    return sectionDetails.keys.isEmpty ? 1 : sectionDetails.keys.first;
  }
}

class HadithEditionEntryModel {
  final int hadithNumber;
  final String text;
  final int? referenceBook;
  final int? referenceHadith;
  final String? grade;
  final String? narrator;

  const HadithEditionEntryModel({
    required this.hadithNumber,
    required this.text,
    this.referenceBook,
    this.referenceHadith,
    this.grade,
    this.narrator,
  });

  factory HadithEditionEntryModel.fromJson(Map<String, dynamic> json) {
    final reference = json['reference'] as Map<String, dynamic>?;
    final grades = json['grades'] as List<dynamic>?;
    String? grade;
    if (grades != null && grades.isNotEmpty) {
      final first = grades.first;
      if (first is Map) grade = first['grade'] as String?;
    }
    return HadithEditionEntryModel(
      hadithNumber: (json['hadithnumber'] as num?)?.toInt() ?? 0,
      text: (json['text'] as String? ?? '').trim(),
      referenceBook: (reference?['book'] as num?)?.toInt(),
      referenceHadith: (reference?['hadith'] as num?)?.toInt(),
      grade: grade,
      narrator: json['narrator'] as String? ?? json['bysection'] as String?,
    );
  }
}
