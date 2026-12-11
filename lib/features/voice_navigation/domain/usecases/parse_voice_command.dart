import '../entities/voice_command.dart';
import '../entities/voice_locale.dart';
import 'voice_feature_table.dart';
import 'voice_phrase_tables.dart';

const Map<String, int> _kEnglishOnes = {
  'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9,
  'ten': 10, 'eleven': 11, 'twelve': 12, 'thirteen': 13, 'fourteen': 14, 'fifteen': 15, 'sixteen': 16,
  'seventeen': 17, 'eighteen': 18, 'nineteen': 19,
};
const Map<String, int> _kEnglishTens = {
  'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70, 'eighty': 80, 'ninety': 90,
};

class ParseVoiceCommand {
  const ParseVoiceCommand();

  VoiceCommand call({required String rawText, required VoiceLocale locale, double engineConfidence = 1.0}) {
    final table = kVoicePhraseTables[locale] ?? kVoicePhraseTables[VoiceLocale.en]!;
    final normalized = _normalize(rawText, table);

    return _matchBookmark(normalized, rawText, locale, table, engineConfidence) ??
        _matchPlayback(normalized, rawText, locale, table, engineConfidence) ??
        _matchSearch(normalized, rawText, locale, table, engineConfidence) ??
        _matchReadingToggle(normalized, rawText, locale, table, engineConfidence) ??
        _matchBackHome(normalized, rawText, locale, table, engineConfidence) ??
        _matchDownload(normalized, rawText, locale, table, engineConfidence) ??
        _matchFeature(normalized, rawText, locale) ??
        _matchEntityNavigation(normalized, rawText, locale, table, engineConfidence) ??
        _matchScreenNavigation(normalized, rawText, locale, table, engineConfidence) ??
        _freeText(normalized, rawText, locale, table);
  }

  String _normalize(String text, VoicePhraseTable table) {
    var result = text.trim().toLowerCase();
    for (final filler in table.fillerPrefixes) {
      if (result.startsWith('$filler ')) {
        result = result.substring(filler.length).trim();
      }
    }
    return result;
  }

  bool _containsAny(String text, Iterable<String> phrases) => phrases.any((p) => text.contains(p));

  String? _longestMatch(String text, Iterable<String> phrases) {
    final matches = phrases.where(text.contains).toList()..sort((a, b) => b.length.compareTo(a.length));
    return matches.isEmpty ? null : matches.first;
  }

  String _stripAll(String text, Iterable<String> phrases) {
    var result = text;
    for (final phrase in phrases) {
      result = result.replaceAll(phrase, ' ');
    }
    return result.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  int? _extractNumber(String text) {
    final digitMatch = RegExp(r'\d+').firstMatch(text);
    if (digitMatch != null) return int.parse(digitMatch.group(0)!);

    final words = text.split(RegExp(r'\s+'));
    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      if (_kEnglishTens.containsKey(word)) {
        final next = i + 1 < words.length ? words[i + 1] : null;
        if (next != null && _kEnglishOnes.containsKey(next) && _kEnglishOnes[next]! < 10) {
          return _kEnglishTens[word]! + _kEnglishOnes[next]!;
        }
        return _kEnglishTens[word];
      }
      if (_kEnglishOnes.containsKey(word)) return _kEnglishOnes[word];
    }
    return null;
  }

  double? _extractSpeed(String text) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(text);
    return match == null ? null : double.tryParse(match.group(0)!);
  }

  Duration? _extractMinutes(String text) {
    final minutes = _extractNumber(text);
    return minutes == null ? null : Duration(minutes: minutes);
  }

  VoiceCommand? _matchBookmark(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    if (_containsAny(text, table.removeBookmarkTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.removeBookmark,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.favoriteTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.favoriteSurah,
        rawText: raw,
        locale: locale,
        confidence: 0.85 * engineConfidence,
      );
    }
    if (_containsAny(text, table.bookmarkTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.bookmarkVerse,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    return null;
  }

  VoiceCommand? _matchPlayback(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    if (_containsAny(text, table.speedTriggers)) {
      final speed = _extractSpeed(text);
      return VoiceCommand(
        type: VoiceCommandType.setPlaybackSpeed,
        rawText: raw,
        locale: locale,
        confidence: (speed != null ? 0.9 : 0.4) * engineConfidence,
        playbackSpeed: speed,
      );
    }
    if (_containsAny(text, table.sleepTimerTriggers)) {
      final duration = _extractMinutes(text);
      return VoiceCommand(
        type: VoiceCommandType.setSleepTimer,
        rawText: raw,
        locale: locale,
        confidence: (duration != null ? 0.9 : 0.5) * engineConfidence,
        sleepDuration: duration,
      );
    }
    if (_containsAny(text, table.stopTriggers)) {
      return VoiceCommand(type: VoiceCommandType.stop, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
    }
    if (_containsAny(text, table.pauseTriggers)) {
      return VoiceCommand(type: VoiceCommandType.pause, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
    }
    if (_containsAny(text, table.resumeTriggers)) {
      return VoiceCommand(type: VoiceCommandType.resume, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
    }
    if (_containsAny(text, table.nextTriggers)) {
      return VoiceCommand(type: VoiceCommandType.nextAyah, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
    }
    if (_containsAny(text, table.previousTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.previousAyah,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.repeatTriggers)) {
      final isSurah = _containsAny(text, table.surahKeyword);
      return VoiceCommand(
        type: isSurah ? VoiceCommandType.repeatSurah : VoiceCommandType.repeatAyah,
        rawText: raw,
        locale: locale,
        confidence: 0.85 * engineConfidence,
      );
    }
    if (_containsAny(text, table.playTriggers)) {
      final remainder = _stripAll(text, table.playTriggers);
      if (_containsAny(remainder, table.juzKeyword)) {
        final juzNumber = _extractNumber(_stripAll(remainder, table.juzKeyword));
        return VoiceCommand(
          type: VoiceCommandType.playJuz,
          rawText: raw,
          locale: locale,
          confidence: (juzNumber != null ? 0.9 : 0.4) * engineConfidence,
          juzNumber: juzNumber,
        );
      }
      final hasAyah = _containsAny(remainder, table.ayahKeyword);
      final hasSurah = _containsAny(remainder, table.surahKeyword);

      String? surahNameQuery;
      int? surahNumber;
      int? ayahNumber;
      if (hasAyah) {
        final withoutAyahWord = _stripAll(remainder, table.ayahKeyword);
        ayahNumber = _extractNumber(withoutAyahWord);
        final nameRemainder =
            _stripAll(withoutAyahWord, table.surahKeyword).replaceAll(RegExp(r'\d+'), '').trim();
        surahNumber = nameRemainder.isEmpty ? null : int.tryParse(nameRemainder);
        surahNameQuery = nameRemainder.isEmpty || surahNumber != null ? null : nameRemainder;
      } else if (hasSurah) {
        final nameRemainder = _stripAll(remainder, table.surahKeyword);
        surahNumber = int.tryParse(nameRemainder) ?? _extractNumber(nameRemainder);
        surahNameQuery = nameRemainder.isEmpty || surahNumber != null ? null : nameRemainder;
      } else if (remainder.isNotEmpty) {
        surahNumber = int.tryParse(remainder) ?? _extractNumber(remainder);
        surahNameQuery = surahNumber != null ? null : remainder;
      }

      return VoiceCommand(
        type: VoiceCommandType.play,
        rawText: raw,
        locale: locale,
        confidence: (surahNameQuery != null || surahNumber != null || ayahNumber != null || remainder.isEmpty
                ? 0.85
                : 0.5) *
            engineConfidence,
        surahNumber: surahNumber,
        surahNameQuery: surahNameQuery,
        ayahNumber: ayahNumber,
      );
    }
    return null;
  }

  VoiceCommand? _matchSearch(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    final trigger = _longestMatch(text, table.searchTriggers);
    if (trigger == null) return null;

    final remainder = _stripAll(text, [trigger]);
    final query = _stripAll(remainder, [...table.arabicWord, ...table.translationWord, ...table.topicWord]);

    final type = _containsAny(text, table.arabicWord)
        ? VoiceCommandType.searchArabic
        : _containsAny(text, table.topicWord)
            ? VoiceCommandType.searchTopic
            : VoiceCommandType.searchTranslation;

    return VoiceCommand(
      type: type,
      rawText: raw,
      locale: locale,
      confidence: (query.isNotEmpty ? 0.85 : 0.4) * engineConfidence,
      searchQuery: query.isEmpty ? null : query,
    );
  }

  VoiceCommand? _matchReadingToggle(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    if (_containsAny(text, table.increaseFontTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.increaseFont,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.decreaseFontTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.decreaseFont,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.nightModeTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.nightMode,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.lightModeTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.lightMode,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.scrollModeTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.scrollMode,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.pageModeTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.pageViewMode,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    return null;
  }

  VoiceCommand? _matchBackHome(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    if (_containsAny(text, table.returnHomeTriggers)) {
      return VoiceCommand(
        type: VoiceCommandType.returnHome,
        rawText: raw,
        locale: locale,
        confidence: 0.9 * engineConfidence,
      );
    }
    if (_containsAny(text, table.goBackTriggers)) {
      return VoiceCommand(type: VoiceCommandType.goBack, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
    }
    return null;
  }

  VoiceCommand? _matchDownload(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    if (!_containsAny(text, table.downloadTriggers)) return null;

    final remainder = _stripAll(text, table.downloadTriggers);
    final nameRemainder = _stripAll(remainder, table.surahKeyword);
    return VoiceCommand(
      type: VoiceCommandType.downloadSurah,
      rawText: raw,
      locale: locale,
      confidence: (nameRemainder.isNotEmpty ? 0.85 : 0.5) * engineConfidence,
      surahNameQuery: nameRemainder.isEmpty ? null : nameRemainder,
    );
  }

  VoiceCommand? _matchEntityNavigation(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    final trigger = _longestMatch(text, table.openTriggers);
    if (trigger == null) return null;

    final remainder = _stripAll(text, [trigger]);
    if (remainder.isEmpty) return null;

    if (_containsAny(remainder, table.screenNames.keys)) return null;

    if (_containsAny(remainder, table.juzKeyword)) {
      final numberText = _stripAll(remainder, table.juzKeyword);
      final juzNumber = _extractNumber(numberText);
      return VoiceCommand(
        type: VoiceCommandType.openJuz,
        rawText: raw,
        locale: locale,
        confidence: (juzNumber != null ? 0.9 : 0.4) * engineConfidence,
        juzNumber: juzNumber,
      );
    }

    if (_containsAny(remainder, table.pageKeyword) && !_containsAny(remainder, table.pageModeTriggers)) {
      final numberText = _stripAll(remainder, table.pageKeyword);
      final pageNumber = _extractNumber(numberText);
      return VoiceCommand(
        type: VoiceCommandType.openPage,
        rawText: raw,
        locale: locale,
        confidence: (pageNumber != null ? 0.9 : 0.4) * engineConfidence,
        pageNumber: pageNumber,
      );
    }

    if (_containsAny(remainder, table.ayahKeyword)) {
      final withoutAyahWord = _stripAll(remainder, table.ayahKeyword);
      final ayahNumber = _extractNumber(withoutAyahWord);

      final nameRemainder =
          _stripAll(withoutAyahWord, table.surahKeyword).replaceAll(RegExp(r'\d+'), '').trim();
      final surahNumber = nameRemainder.isEmpty ? null : int.tryParse(nameRemainder);
      return VoiceCommand(
        type: VoiceCommandType.openAyah,
        rawText: raw,
        locale: locale,
        confidence: (ayahNumber != null ? 0.9 : 0.4) * engineConfidence,
        ayahNumber: ayahNumber,
        surahNumber: surahNumber,
        surahNameQuery: nameRemainder.isEmpty || surahNumber != null ? null : nameRemainder,
      );
    }

    final nameRemainder = _stripAll(remainder, table.surahKeyword);
    if (nameRemainder.isEmpty) return null;

    final surahNumber = int.tryParse(nameRemainder) ?? _extractNumber(nameRemainder);
    return VoiceCommand(
      type: VoiceCommandType.openSurah,
      rawText: raw,
      locale: locale,
      confidence: 0.8 * engineConfidence,
      surahNumber: surahNumber,
      surahNameQuery: surahNumber == null ? nameRemainder : null,
    );
  }

  /// Matches a phrase as a whole word for Latin script (so "dua" does not fire
  /// inside another word) and as a plain substring for Urdu/Arabic.
  bool _phraseMatches(String text, String phrase) {
    final isLatin = RegExp(r'^[\x00-\x7F]+$').hasMatch(phrase);
    if (!isLatin) return text.contains(phrase);
    return RegExp('(^|[^a-z0-9])${RegExp.escape(phrase)}(\$|[^a-z0-9])').hasMatch(text);
  }

  VoiceCommand? _matchFeature(String text, String raw, VoiceLocale locale) {
    VoiceFeature? best;
    var bestLength = 0;
    // Check the spoken locale first, then the others, so a user who mixes
    // languages ("open tasbih" inside an Urdu session) is still understood.
    final locales = [locale, ...VoiceLocale.values.where((l) => l != locale)];
    for (final feature in kVoiceFeatures) {
      for (final l in locales) {
        for (final phrase in feature.phrases[l] ?? const <String>[]) {
          if (phrase.length > bestLength && _phraseMatches(text, phrase)) {
            best = feature;
            bestLength = phrase.length;
          }
        }
      }
    }
    if (best == null) return null;
    return VoiceCommand(
      type: VoiceCommandType.openFeature,
      rawText: raw,
      locale: locale,
      confidence: 0.9,
      featureId: best.id,
    );
  }

  /// Anything not recognised as a command: the executor tries it as a Surah
  /// name first and otherwise searches the Quran for it.
  VoiceCommand _freeText(String text, String raw, VoiceLocale locale, VoicePhraseTable table) {
    final query = _stripAll(text, [...table.openTriggers, ...table.surahKeyword]);
    if (query.length < 2) {
      return VoiceCommand(type: VoiceCommandType.unknown, rawText: raw, locale: locale, confidence: 0);
    }
    return VoiceCommand(
      type: VoiceCommandType.freeText,
      rawText: raw,
      locale: locale,
      confidence: 0.6,
      searchQuery: query,
    );
  }

  VoiceCommand? _matchScreenNavigation(
    String text,
    String raw,
    VoiceLocale locale,
    VoicePhraseTable table,
    double engineConfidence,
  ) {
    final trigger = _longestMatch(text, table.openTriggers);
    final searchSpace = trigger == null ? text : _stripAll(text, [trigger]);

    final matchedKey = _longestMatch(searchSpace, table.screenNames.keys);
    if (matchedKey == null) return null;

    final index = table.screenNames[matchedKey]!;
    final type = switch (kScreenNameOrder[index]) {
      'home' => VoiceCommandType.openHome,
      'quran' => VoiceCommandType.openQuran,
      'reader' => VoiceCommandType.openReader,
      'search' => VoiceCommandType.openSearch,
      'bookmarks' => VoiceCommandType.openBookmarksScreen,
      'downloads' => VoiceCommandType.openDownloads,
      'settings' => VoiceCommandType.openSettingsScreen,
      'prayerTimes' => VoiceCommandType.openPrayerTimes,
      'qibla' => VoiceCommandType.openQibla,
      'learnQuran' => VoiceCommandType.openLearnQuran,
      _ => VoiceCommandType.unknown,
    };

    return VoiceCommand(type: type, rawText: raw, locale: locale, confidence: 0.9 * engineConfidence);
  }
}
