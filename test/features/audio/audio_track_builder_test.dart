import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/audio/presentation/utils/audio_track_builder.dart';
import 'package:noor_quran/features/juz/data/models/juz_ayah_model.dart';
import 'package:noor_quran/features/juz/data/models/juz_detail_model.dart';
import 'package:noor_quran/features/reader/data/models/ayah_model.dart';
import 'package:noor_quran/features/reader/data/models/surah_detail_model.dart';

void main() {
  const tSurahDetail = SurahDetailModel(
    number: 1,
    nameArabic: 'سورة الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    ayahs: [
      AyahModel(globalNumber: 1, numberInSurah: 1, arabicText: 'بِسْمِ اللَّهِ', translationText: 'a', page: 1, juz: 1),
      AyahModel(globalNumber: 2, numberInSurah: 2, arabicText: 'الْحَمْدُ لِلَّهِ', translationText: 'b', page: 1, juz: 1),
    ],
  );

  test('fromSurahDetail builds one track per Ayah with the correct CDN URL', () {
    final tracks = AudioTrackBuilder.fromSurahDetail(tSurahDetail, 'ar.alafasy');

    expect(tracks.length, 2);
    expect(tracks[0].globalAyahNumber, 1);
    expect(tracks[0].surahNumber, 1);
    expect(tracks[0].ayahNumberInSurah, 1);
    expect(tracks[0].audioUrl, 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/1.mp3');
    expect(tracks[1].audioUrl, 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/2.mp3');
  });

  test('fromJuzDetail builds tracks tagged with each Ayah\'s own Surah', () {
    const tJuzDetail = JuzDetailModel(
      juzNumber: 1,
      ayahs: [
        JuzAyahModel(
          ayah: AyahModel(globalNumber: 1, numberInSurah: 1, arabicText: 'a', translationText: 'a', page: 1, juz: 1),
          surahNumber: 1,
          surahNameEnglish: 'Al-Faatiha',
        ),
        JuzAyahModel(
          ayah: AyahModel(globalNumber: 8, numberInSurah: 1, arabicText: 'b', translationText: 'b', page: 2, juz: 1),
          surahNumber: 2,
          surahNameEnglish: 'Al-Baqara',
        ),
      ],
    );

    final tracks = AudioTrackBuilder.fromJuzDetail(tJuzDetail, 'ar.husary');

    expect(tracks[0].surahNameEnglish, 'Al-Faatiha');
    expect(tracks[1].surahNameEnglish, 'Al-Baqara');
    expect(tracks[1].audioUrl, 'https://cdn.islamic.network/quran/audio/128/ar.husary/8.mp3');
  });
}
