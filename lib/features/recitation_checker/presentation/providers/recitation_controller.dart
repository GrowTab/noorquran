import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../domain/recitation_compare.dart';

enum RecitationPhase { idle, listening, done, error }

class RecitationState {
  final RecitationPhase phase;
  final String heard;
  final RecitationResult? result;
  final String? error;

  const RecitationState({this.phase = RecitationPhase.idle, this.heard = '', this.result, this.error});
}

class RecitationController extends AutoDisposeNotifier<RecitationState> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  List<String> _expected = const [];
  bool _finished = false;

  @override
  RecitationState build() {
    ref.onDispose(() {
      try {
        _speech.cancel();
      } catch (_) {}
    });
    return const RecitationState();
  }

  Future<void> start(List<String> expectedWords) async {
    if (expectedWords.isEmpty) return;
    _expected = expectedWords;
    _finished = false;
    state = const RecitationState(phase: RecitationPhase.listening);
    try {
      final ok = await _speech.initialize(
        onError: (e) {
          if (_finished) return;
          // "no match" simply means nothing was heard.
          if (e.errorMsg.contains('no_match') || e.errorMsg.contains('speech_timeout')) {
            _finish();
          } else {
            _finished = true;
            state = RecitationState(phase: RecitationPhase.error, error: e.errorMsg);
          }
        },
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && !_finished) _finish();
        },
      );
      if (!ok) {
        state = const RecitationState(phase: RecitationPhase.error, error: 'unavailable');
        return;
      }
      // Prefer an Arabic locale the device really has; fall back to ar_SA.
      var localeId = 'ar_SA';
      try {
        final locales = await _speech.locales();
        final arabic = locales.where((l) => l.localeId.toLowerCase().startsWith('ar')).toList();
        if (arabic.isNotEmpty && !arabic.any((l) => l.localeId == localeId)) localeId = arabic.first.localeId;
      } catch (_) {}

      await _speech.listen(
        onResult: (r) {
          state = RecitationState(phase: RecitationPhase.listening, heard: r.recognizedWords);
          if (r.finalResult) _finish();
        },
        localeId: localeId,
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 4),
        listenOptions: stt.SpeechListenOptions(partialResults: true, listenMode: stt.ListenMode.dictation),
      );
    } catch (e) {
      debugPrint('Recitation start failed: $e');
      state = RecitationState(phase: RecitationPhase.error, error: '$e');
    }
  }

  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
    if (!_finished) _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    final heard = state.heard;
    state = RecitationState(
      phase: RecitationPhase.done,
      heard: heard,
      result: compareRecitation(expectedWords: _expected, spokenText: heard),
    );
  }

  void reset() {
    _finished = true;
    try {
      _speech.cancel();
    } catch (_) {}
    state = const RecitationState();
  }
}

final recitationControllerProvider =
    NotifierProvider.autoDispose<RecitationController, RecitationState>(RecitationController.new);
