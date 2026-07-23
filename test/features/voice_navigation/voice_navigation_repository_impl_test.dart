import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/services/microphone_permission_service.dart';
import 'package:noor_quran/features/voice_navigation/data/datasources/speech_recognition_datasource.dart';
import 'package:noor_quran/features/voice_navigation/data/datasources/tts_datasource.dart';
import 'package:noor_quran/features/voice_navigation/data/repositories/voice_navigation_repository_impl.dart';
import 'package:noor_quran/features/voice_navigation/domain/entities/voice_locale.dart';
import 'package:permission_handler/permission_handler.dart';

class MockSpeechDataSource extends Mock implements SpeechRecognitionDataSource {}

class MockTtsDataSource extends Mock implements TtsDataSource {}

class MockMicrophonePermissionService extends Mock implements MicrophonePermissionService {}

void main() {
  late VoiceNavigationRepositoryImpl repository;
  late MockSpeechDataSource speechDataSource;
  late MockTtsDataSource ttsDataSource;
  late MockMicrophonePermissionService permissionService;

  setUp(() {
    speechDataSource = MockSpeechDataSource();
    ttsDataSource = MockTtsDataSource();
    permissionService = MockMicrophonePermissionService();
    repository = VoiceNavigationRepositoryImpl(
      speechDataSource: speechDataSource,
      ttsDataSource: ttsDataSource,
      permissionService: permissionService,
    );
  });

  group('startListening', () {
    test('returns MicrophonePermissionFailure when permission is denied', () async {
      when(() => permissionService.ensurePermission()).thenAnswer((_) async => false);

      final result = await repository.startListening(locale: VoiceLocale.en);

      expect(result, const Left(MicrophonePermissionFailure()));
      verifyNever(() => speechDataSource.initialize());
    });

    test('returns SpeechRecognitionUnavailableFailure when the engine fails to init', () async {
      when(() => permissionService.ensurePermission()).thenAnswer((_) async => true);
      when(() => speechDataSource.initialize()).thenAnswer((_) async => false);

      final result = await repository.startListening(locale: VoiceLocale.en);

      expect(result, const Left(SpeechRecognitionUnavailableFailure()));
    });

    test('starts listening with the requested locale on success', () async {
      when(() => permissionService.ensurePermission()).thenAnswer((_) async => true);
      when(() => speechDataSource.initialize()).thenAnswer((_) async => true);
      when(() => speechDataSource.listen(locale: VoiceLocale.ar, continuous: true)).thenAnswer((_) async {});

      final result = await repository.startListening(locale: VoiceLocale.ar, continuous: true);

      expect(result, const Right(unit));
      verify(() => speechDataSource.listen(locale: VoiceLocale.ar, continuous: true)).called(1);
    });
  });

  group('hasMicrophonePermission', () {
    test('reflects the permission service status', () async {
      when(() => permissionService.checkPermission()).thenAnswer((_) async => PermissionStatus.granted);

      expect(await repository.hasMicrophonePermission(), isTrue);
    });
  });

  group('speak', () {
    test('delegates to the TTS data source', () async {
      when(() => ttsDataSource.speak('hello', locale: VoiceLocale.en)).thenAnswer((_) async {});

      await repository.speak('hello', locale: VoiceLocale.en);

      verify(() => ttsDataSource.speak('hello', locale: VoiceLocale.en)).called(1);
    });
  });
}
