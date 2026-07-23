import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../search/data/search_di.dart';
import '../../data/voice_navigation_di.dart';
import '../../domain/entities/recognized_command_result.dart';
import '../../domain/entities/speech_recognition_update.dart';
import '../../domain/entities/voice_command.dart';
import '../../domain/entities/voice_recognition_state.dart';
import 'voice_locale_provider.dart';

/// Owns the mic lifecycle (permission, listen/stop, live partial/final
/// text) and command parsing. Executing a parsed command requires
/// `BuildContext` (for navigation) so that step is deliberately left to the
/// UI layer (`VoiceOverlay`), which listens for a confident [VoiceCommand]
/// via `lastCommand` and reports back via [completeExecution].
class VoiceNavigationController extends Notifier<VoiceRecognitionState> {
  StreamSubscription<SpeechRecognitionUpdate>? _updatesSub;
  StreamSubscription<VoiceErrorReason>? _errorsSub;

  @override
  VoiceRecognitionState build() {
    final repository = ref.watch(voiceNavigationRepositoryProvider);
    final locale = ref.watch(voiceLocaleProvider);

    _updatesSub = repository.recognitionUpdates.listen(_onRecognitionUpdate);
    _errorsSub = repository.recognitionErrors.listen(_onRecognitionError);

    ref.onDispose(() {
      _updatesSub?.cancel();
      _errorsSub?.cancel();
    });

    return VoiceRecognitionState(locale: locale);
  }

  Future<void> startListening({bool continuous = false}) async {
    state = state.copyWith(
      status: VoiceListeningStatus.listening,
      continuousMode: continuous,
      partialText: '',
      feedbackMessage: '',
      suggestions: const [],
      clearLastCommand: true,
      errorReason: VoiceErrorReason.none,
    );

    final result = await ref
        .read(voiceNavigationRepositoryProvider)
        .startListening(locale: state.locale, continuous: continuous);

    result.fold((failure) {
      final reason = failure.message.toLowerCase().contains('permission')
          ? VoiceErrorReason.permissionDenied
          : VoiceErrorReason.microphoneUnavailable;
      state = state.copyWith(status: VoiceListeningStatus.error, errorReason: reason, feedbackMessage: failure.message);
      ref.read(voiceNavigationRepositoryProvider).speak(failure.message, locale: state.locale);
    }, (_) {});
  }

  Future<void> stopListening() async {
    await ref.read(voiceNavigationRepositoryProvider).stopListening();
    if (state.status == VoiceListeningStatus.listening) {
      state = state.copyWith(status: VoiceListeningStatus.idle);
    }
  }

  void _onRecognitionUpdate(SpeechRecognitionUpdate update) {
    if (!update.isFinal) {
      state = state.copyWith(status: VoiceListeningStatus.listening, partialText: update.text);
      return;
    }

    if (update.text.trim().isEmpty) {
      state = state.copyWith(
        status: VoiceListeningStatus.error,
        errorReason: VoiceErrorReason.unknownCommand,
        feedbackMessage: '',
      );
      return;
    }

    final command = ref
        .read(parseVoiceCommandProvider)
        .call(rawText: update.text, locale: state.locale, engineConfidence: update.confidence);

    if (!command.isConfident) {
      state = state.copyWith(
        status: VoiceListeningStatus.error,
        errorReason: VoiceErrorReason.lowConfidence,
        lastCommand: command,
        partialText: update.text,
        suggestions: _suggestionsFor(command),
      );
      return;
    }

    state = state.copyWith(status: VoiceListeningStatus.processing, lastCommand: command, partialText: update.text);
  }

  List<String> _suggestionsFor(VoiceCommand command) {
    final query = command.surahNameQuery;
    if (query == null || query.isEmpty) return const [];
    return ref
        .read(getSurahQuickMatchesProvider)
        .call(query)
        .take(3)
        .map((m) => m.nameEnglish)
        .toList();
  }

  void _onRecognitionError(VoiceErrorReason reason) {
    state = state.copyWith(status: VoiceListeningStatus.error, errorReason: reason);
  }

  /// Called by the UI once it has executed `state.lastCommand` (or decided
  /// it couldn't), so the controller can surface feedback and, in
  /// continuous mode, start listening again.
  Future<void> completeExecution(RecognizedCommandResult result) async {
    state = state.copyWith(
      status: result.success ? VoiceListeningStatus.success : VoiceListeningStatus.error,
      feedbackMessage: result.message,
      suggestions: result.suggestions,
    );

    await ref.read(voiceNavigationRepositoryProvider).speak(result.message, locale: state.locale);

    if (state.continuousMode) {
      await startListening(continuous: true);
    }
  }

  void reset() {
    state = state.copyWith(
      status: VoiceListeningStatus.idle,
      partialText: '',
      feedbackMessage: '',
      suggestions: const [],
      clearLastCommand: true,
      errorReason: VoiceErrorReason.none,
    );
  }
}

final voiceNavigationControllerProvider =
    NotifierProvider<VoiceNavigationController, VoiceRecognitionState>(VoiceNavigationController.new);
