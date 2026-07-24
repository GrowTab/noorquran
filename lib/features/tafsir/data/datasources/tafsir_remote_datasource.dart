import 'package:dio/dio.dart';

import '../../../../core/constants/quran_com_api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/surah_introduction_model.dart';
import '../models/tafsir_content_model.dart';
import '../models/tafsir_source_model.dart';
import '../models/word_translation_model.dart';

/// Fetches authentic Tafsir texts, Surah background, and word-by-word data
/// from the Quran.com Content API (https://api.quran.com/api/v4). No text
/// returned from here is ever altered beyond basic HTML-tag stripping.
abstract class TafsirRemoteDataSource {
  Future<List<TafsirSourceModel>> getAvailableTafsirSources();
  Future<TafsirContentModel> getTafsir({required int resourceId, required String verseKey});
  Future<SurahIntroductionModel> getSurahIntroduction(int surahNumber);
  Future<List<WordTranslationModel>> getWordByWord(String verseKey);
}

class TafsirRemoteDataSourceImpl implements TafsirRemoteDataSource {
  final Dio dio;

  const TafsirRemoteDataSourceImpl(this.dio);

  @override
  Future<List<TafsirSourceModel>> getAvailableTafsirSources() async {
    try {
      final results = <TafsirSourceModel>[];
      final seenIds = <int>{};
      for (final language in const ['en', 'ar', 'ur']) {
        final response = await dio.get(QuranComApiConstants.tafsirResourcesByLanguage(language));
        final resources = response.data['tafsirs'] as List<dynamic>;
        for (final r in resources) {
          final model = TafsirSourceModel.fromJson(r as Map<String, dynamic>);
          if (seenIds.add(model.id)) results.add(model);
        }
      }
      if (results.isEmpty) throw const ServerException('No Tafsir sources returned by the API.');
      return results;
    } on DioException {
      throw const ServerException('Failed to fetch the list of Tafsir sources.');
    } on TypeError {
      throw const ParsingException();
    }
  }

  @override
  Future<TafsirContentModel> getTafsir({required int resourceId, required String verseKey}) async {
    try {
      final response = await dio.get(QuranComApiConstants.tafsirByResource(resourceId, verseKey));
      return TafsirContentModel.fromJson(response.data as Map<String, dynamic>, verseKey: verseKey);
    } on DioException {
      throw const ServerException('Failed to fetch Tafsir for this Ayah.');
    } on TypeError {
      throw const ParsingException();
    }
  }

  @override
  Future<SurahIntroductionModel> getSurahIntroduction(int surahNumber) async {
    try {
      final chapterResponse = await dio.get(QuranComApiConstants.chapter(surahNumber));
      Map<String, dynamic>? infoJson;
      try {
        final infoResponse = await dio.get(QuranComApiConstants.chapterInfo(surahNumber));
        infoJson = infoResponse.data as Map<String, dynamic>;
      } on DioException {
        // Chapter info is a nice-to-have; the overview simply stays null if unavailable.
      }
      return SurahIntroductionModel.fromJson(
        chapterJson: chapterResponse.data as Map<String, dynamic>,
        infoJson: infoJson,
      );
    } on DioException {
      throw const ServerException('Failed to fetch this Surah\'s introduction.');
    } on TypeError {
      throw const ParsingException();
    }
  }

  @override
  Future<List<WordTranslationModel>> getWordByWord(String verseKey) async {
    try {
      final response = await dio.get(QuranComApiConstants.verseByKey(verseKey));
      final words = response.data['verse']['words'] as List<dynamic>;
      return words
          .map((w) => WordTranslationModel.fromJson(w as Map<String, dynamic>))
          .where((w) => w.arabicText.isNotEmpty)
          .toList();
    } on DioException {
      throw const ServerException('Failed to fetch word-by-word data for this Ayah.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
