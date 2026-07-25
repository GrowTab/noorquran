import 'package:equatable/equatable.dart';

import 'speaker_gender.dart';

/// A named speaker (or narration voice) attributable to Quranic dialogue.
class QuranSpeaker extends Equatable {
  final String name;
  final SpeakerGender gender;

  const QuranSpeaker({required this.name, required this.gender});

  @override
  List<Object?> get props => [name, gender];
}

/// Default narration voice used for ayahs that are narrated description
/// rather than direct speech (e.g. "And Musa said...").
const QuranSpeaker kNarratorSpeaker = QuranSpeaker(name: 'Narrator', gender: SpeakerGender.neutral);

/// Speech directly attributed to Allah (SWT).
const QuranSpeaker kAllahSpeaker = QuranSpeaker(name: 'Allah (SWT)', gender: SpeakerGender.neutral);

/// Fallback when a speaker cannot be determined.
const QuranSpeaker kUnknownSpeaker = QuranSpeaker(name: 'Unknown', gender: SpeakerGender.neutral);
