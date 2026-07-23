import 'package:equatable/equatable.dart';

/// A single emission from the live speech recognition stream — either a
/// partial (still-listening) result or the final transcript for an
/// utterance, each with the engine's own confidence score.
class SpeechRecognitionUpdate extends Equatable {
  final String text;
  final double confidence;
  final bool isFinal;

  const SpeechRecognitionUpdate({required this.text, required this.confidence, required this.isFinal});

  @override
  List<Object?> get props => [text, confidence, isFinal];
}
