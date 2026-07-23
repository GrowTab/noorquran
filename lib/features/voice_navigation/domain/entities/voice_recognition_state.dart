import 'package:equatable/equatable.dart';

import 'voice_command.dart';
import 'voice_locale.dart';

enum VoiceListeningStatus { idle, listening, processing, success, error }

enum VoiceErrorReason {
  none,
  permissionDenied,
  microphoneUnavailable,
  recognitionTimeout,
  networkUnavailable,
  unknownCommand,
  lowConfidence,
}

/// Everything the mic FAB and voice overlay need to render at any moment:
/// current lifecycle status, live partial/final recognized text, the parsed
/// command once available, and feedback to show/speak.
class VoiceRecognitionState extends Equatable {
  final VoiceListeningStatus status;
  final VoiceLocale locale;
  final bool continuousMode;
  final String partialText;
  final VoiceCommand? lastCommand;
  final String feedbackMessage;
  final List<String> suggestions;
  final VoiceErrorReason errorReason;

  const VoiceRecognitionState({
    this.status = VoiceListeningStatus.idle,
    this.locale = VoiceLocale.en,
    this.continuousMode = false,
    this.partialText = '',
    this.lastCommand,
    this.feedbackMessage = '',
    this.suggestions = const [],
    this.errorReason = VoiceErrorReason.none,
  });

  bool get isListening => status == VoiceListeningStatus.listening;
  bool get isBusy => status == VoiceListeningStatus.listening || status == VoiceListeningStatus.processing;

  VoiceRecognitionState copyWith({
    VoiceListeningStatus? status,
    VoiceLocale? locale,
    bool? continuousMode,
    String? partialText,
    VoiceCommand? lastCommand,
    bool clearLastCommand = false,
    String? feedbackMessage,
    List<String>? suggestions,
    VoiceErrorReason? errorReason,
  }) =>
      VoiceRecognitionState(
        status: status ?? this.status,
        locale: locale ?? this.locale,
        continuousMode: continuousMode ?? this.continuousMode,
        partialText: partialText ?? this.partialText,
        lastCommand: clearLastCommand ? null : (lastCommand ?? this.lastCommand),
        feedbackMessage: feedbackMessage ?? this.feedbackMessage,
        suggestions: suggestions ?? this.suggestions,
        errorReason: errorReason ?? this.errorReason,
      );

  @override
  List<Object?> get props => [
        status,
        locale,
        continuousMode,
        partialText,
        lastCommand,
        feedbackMessage,
        suggestions,
        errorReason,
      ];
}
