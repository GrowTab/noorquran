import 'package:equatable/equatable.dart';

import 'surah_lesson_line.dart';

/// A short Surah broken into line-by-line lessons. Backs Module 8
/// (Learn Surahs) — Al-Fatiha, Al-Ikhlas, Al-Falaq, An-Nas, Al-Kawthar,
/// Al-Asr, An-Nasr, Quraysh.
class SurahLesson extends Equatable {
  final String id;
  final String name;
  final List<SurahLessonLine> lines;

  const SurahLesson({required this.id, required this.name, required this.lines});

  @override
  List<Object?> get props => [id, name, lines];
}
