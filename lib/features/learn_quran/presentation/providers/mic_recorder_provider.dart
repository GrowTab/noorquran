import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Recording session state for the Pronunciation/Practice screens'
/// "record yourself" feature: start/stop and the resulting file, only.
class MicRecorderState extends Equatable {
  final bool isRecording;
  final String? recordedFilePath;
  final String? error;

  const MicRecorderState({this.isRecording = false, this.recordedFilePath, this.error});

  MicRecorderState copyWith({bool? isRecording, String? recordedFilePath, String? error, bool clearError = false}) =>
      MicRecorderState(
        isRecording: isRecording ?? this.isRecording,
        recordedFilePath: recordedFilePath ?? this.recordedFilePath,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [isRecording, recordedFilePath, error];
}

/// Thin wrapper around the `record` package's [AudioRecorder]. Deliberately
/// scoped to capture + playback only — see [stop] for where a pronunciation
/// score would eventually be computed.
class MicRecorderNotifier extends Notifier<MicRecorderState> {
  late final AudioRecorder _recorder;

  @override
  MicRecorderState build() {
    _recorder = AudioRecorder();
    ref.onDispose(_recorder.dispose);
    return const MicRecorderState();
  }

  Future<void> startRecording(String lessonId) async {
    try {
      if (!await _recorder.hasPermission()) {
        state = state.copyWith(error: 'Microphone permission was denied.');
        return;
      }
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/learn_quran_$lessonId.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      state = state.copyWith(isRecording: true, clearError: true);
    } catch (_) {
      state = state.copyWith(error: 'Could not start recording.');
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await _recorder.stop();
      state = state.copyWith(isRecording: false, recordedFilePath: path);
      // scoring/comparison engine intentionally deferred — needs a
      // speech-analysis service decision. For now the user just plays back
      // [recordedFilePath] next to the reference audio and compares by ear.
    } catch (_) {
      state = state.copyWith(isRecording: false, error: 'Could not save the recording.');
    }
  }

  void reset() => state = const MicRecorderState();
}

final micRecorderProvider = NotifierProvider<MicRecorderNotifier, MicRecorderState>(MicRecorderNotifier.new);
