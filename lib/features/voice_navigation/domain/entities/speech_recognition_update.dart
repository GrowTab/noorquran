import 'package:equatable/equatable.dart';

class SpeechRecognitionUpdate extends Equatable {
  final String text;
  final double confidence;
  final bool isFinal;

  const SpeechRecognitionUpdate({required this.text, required this.confidence, required this.isFinal});

  @override
  List<Object?> get props => [text, confidence, isFinal];
}
