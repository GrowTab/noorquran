# Missing Learn Quran audio files

None of these paths exist in the repo yet — only empty placeholder
folders (`.gitkeep`). Every "Play Reference" button across the Learn
Quran modules (Pronunciation, Harakat, Tajweed, Learn Surahs) fails
with "Audio unavailable" because of this. Drop real `.mp3` recordings
at these exact paths (relative to project root) to fix it.

## Letters (28 files) — `assets/audio/learn_quran/letters/`
alif.mp3, ba.mp3, ta.mp3, tha.mp3, jeem.mp3, haa.mp3, khaa.mp3, dal.mp3,
dhal.mp3, raa.mp3, zay.mp3, seen.mp3, sheen.mp3, sad.mp3, dad.mp3,
taa.mp3, dhaa.mp3, ain.mp3, ghain.mp3, fa.mp3, qaf.mp3, kaf.mp3,
lam.mp3, meem.mp3, noon.mp3, ha.mp3, waw.mp3, ya.mp3

## Harakat (9 files) — `assets/audio/learn_quran/harakat/`
fatha.mp3, kasra.mp3, damma.mp3, sukoon.mp3, shaddah.mp3, madd.mp3,
tanween_fath.mp3, tanween_kasr.mp3, tanween_damm.mp3

## Tajweed (12 files) — `assets/audio/learn_quran/tajweed/`
ghunnah.mp3, ghunnah_comparison.mp3, idgham.mp3, idgham_comparison.mp3,
ikhfa.mp3, ikhfa_comparison.mp3, iqlab.mp3, iqlab_comparison.mp3,
madd.mp3, madd_comparison.mp3, qalqalah.mp3, qalqalah_comparison.mp3

## Surah lines (23 files) — `assets/audio/learn_quran/surahs/`
al_fatiha_1.mp3 .. al_fatiha_7.mp3 (7)
al_ikhlas_1.mp3 .. al_ikhlas_4.mp3 (4)
al_falaq_1.mp3 .. al_falaq_5.mp3 (5)
an_nas_1.mp3 .. an_nas_6.mp3 (6)
(plus intro line audio if added later)

## Per-word audio (87 files) — `assets/audio/learn_quran/words/`
Pattern: `{surahId}_{lineId}_w{index}.mp3`

al_fatiha_fatiha_1_w0.mp3 .. w3.mp3
al_fatiha_fatiha_2_w0.mp3 .. w3.mp3
al_fatiha_fatiha_3_w0.mp3 .. w1.mp3
al_fatiha_fatiha_4_w0.mp3 .. w2.mp3
al_fatiha_fatiha_5_w0.mp3 .. w3.mp3
al_fatiha_fatiha_6_w0.mp3 .. w2.mp3
al_fatiha_fatiha_7_w0.mp3 .. w8.mp3
al_ikhlas_ikhlas_1_w0.mp3 .. w3.mp3
al_ikhlas_ikhlas_2_w0.mp3 .. w1.mp3
al_ikhlas_ikhlas_3_w0.mp3 .. w3.mp3
al_ikhlas_ikhlas_4_w0.mp3 .. w4.mp3
al_falaq_falaq_1_w0.mp3 .. w3.mp3
al_falaq_falaq_2_w0.mp3 .. w3.mp3
al_falaq_falaq_3_w0.mp3 .. w4.mp3
al_falaq_falaq_4_w0.mp3 .. w4.mp3
al_falaq_falaq_5_w0.mp3 .. w4.mp3
an_nas_nas_1_w0.mp3 .. w3.mp3
an_nas_nas_2_w0.mp3 .. w1.mp3
an_nas_nas_3_w0.mp3 .. w1.mp3
an_nas_nas_4_w0.mp3 .. w3.mp3
an_nas_nas_5_w0.mp3 .. w4.mp3
an_nas_nas_6_w0.mp3 .. w2.mp3

**Total: 28 + 9 + 12 + 23 + 87 = 159 audio files needed.**

Source: paths extracted directly from
`lib/features/learn_quran/data/datasources/{arabic_letters,harakat,tajweed,surah_lessons}_local_datasource.dart`.
