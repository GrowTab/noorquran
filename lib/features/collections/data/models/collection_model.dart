import '../../domain/entities/collection.dart';

class CollectionAyahModel extends CollectionAyah {
  const CollectionAyahModel({
    required super.globalAyahNumber,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.surahNameArabic,
    required super.ayahNumberInSurah,
    required super.arabicText,
    required super.translationText,
    required super.addedAt,
  });

  factory CollectionAyahModel.fromJson(Map<String, dynamic> json) => CollectionAyahModel(
        globalAyahNumber: json['globalAyahNumber'] as int,
        surahNumber: json['surahNumber'] as int,
        surahNameEnglish: json['surahNameEnglish'] as String,
        surahNameArabic: json['surahNameArabic'] as String,
        ayahNumberInSurah: json['ayahNumberInSurah'] as int,
        arabicText: json['arabicText'] as String,
        translationText: json['translationText'] as String,
        addedAt: DateTime.parse(json['addedAt'] as String),
      );

  factory CollectionAyahModel.fromEntity(CollectionAyah ayah) => CollectionAyahModel(
        globalAyahNumber: ayah.globalAyahNumber,
        surahNumber: ayah.surahNumber,
        surahNameEnglish: ayah.surahNameEnglish,
        surahNameArabic: ayah.surahNameArabic,
        ayahNumberInSurah: ayah.ayahNumberInSurah,
        arabicText: ayah.arabicText,
        translationText: ayah.translationText,
        addedAt: ayah.addedAt,
      );

  Map<String, dynamic> toJson() => {
        'globalAyahNumber': globalAyahNumber,
        'surahNumber': surahNumber,
        'surahNameEnglish': surahNameEnglish,
        'surahNameArabic': surahNameArabic,
        'ayahNumberInSurah': ayahNumberInSurah,
        'arabicText': arabicText,
        'translationText': translationText,
        'addedAt': addedAt.toIso8601String(),
      };
}

class CollectionModel extends Collection {
  const CollectionModel({
    required super.id,
    required super.name,
    required super.isPreset,
    required super.createdAt,
    required super.ayahs,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) => CollectionModel(
        id: json['id'] as String,
        name: json['name'] as String,
        isPreset: json['isPreset'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
        ayahs: (json['ayahs'] as List<dynamic>? ?? [])
            .map((e) => CollectionAyahModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  factory CollectionModel.fromEntity(Collection collection) => CollectionModel(
        id: collection.id,
        name: collection.name,
        isPreset: collection.isPreset,
        createdAt: collection.createdAt,
        ayahs: collection.ayahs,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isPreset': isPreset,
        'createdAt': createdAt.toIso8601String(),
        'ayahs': ayahs.map((a) => CollectionAyahModel.fromEntity(a).toJson()).toList(),
      };
}
