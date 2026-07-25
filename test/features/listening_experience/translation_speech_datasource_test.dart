import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:noor_quran/features/listening_experience/data/datasources/translation_speech_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_tts');
  final calls = <MethodCall>[];
  List<Map<String, String>> mockVoices = const [];

  setUp(() {
    calls.clear();
    mockVoices = const [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'awaitSpeakCompletion':
        case 'setLanguage':
        case 'setVoice':
        case 'speak':
          return 1;
        case 'getVoices':
          return mockVoices;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('sets the language before speaking', () async {
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('Test', languageCode: 'en-US');

    final setLanguageCall = calls.firstWhere((c) => c.method == 'setLanguage');
    expect(setLanguageCall.arguments, 'en-US');
    expect(calls.any((c) => c.method == 'speak'), isTrue);
  });

  test('does not re-apply the language when it is unchanged between calls', () async {
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('First', languageCode: 'en-US');
    await dataSource.speak('Second', languageCode: 'en-US');

    final setLanguageCalls = calls.where((c) => c.method == 'setLanguage').toList();
    expect(setLanguageCalls, hasLength(1));
  });

  test('re-applies the language when it changes between calls', () async {
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('First', languageCode: 'en-US');
    await dataSource.speak('Second', languageCode: 'fr-FR');

    final setLanguageCalls = calls.where((c) => c.method == 'setLanguage').toList();
    expect(setLanguageCalls, hasLength(2));
  });

  test('does nothing for empty text', () async {
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());
    calls.clear();

    await dataSource.speak('', languageCode: 'en-US');

    expect(calls, isEmpty);
  });

  test('picks a male voice even when the device reports locale with an underscore', () async {
    // Regression: devices reporting "en_US" (underscore) instead of "en-US"
    // used to match nothing against the "en-us" prefix check, so setVoice
    // was skipped entirely and the OS default (often female) voice was used.
    mockVoices = const [
      {'name': 'Samantha', 'locale': 'en_US'},
      {'name': 'Aaron', 'locale': 'en_US'},
    ];
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('Hello', languageCode: 'en-US');

    final setVoiceCall = calls.firstWhere((c) => c.method == 'setVoice');
    expect((setVoiceCall.arguments as Map)['name'], 'Aaron');
  });

  test('prefers a curated male narrator when available', () async {
    mockVoices = const [
      {'name': 'Karen', 'locale': 'en-US'},
      {'name': 'en-us-x-iom-local', 'locale': 'en-US'},
      {'name': 'Aaron', 'locale': 'en-US'},
    ];
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('Hello', languageCode: 'en-US');

    final setVoiceCall = calls.firstWhere((c) => c.method == 'setVoice');
    expect((setVoiceCall.arguments as Map)['name'], 'en-us-x-iom-local');
  });

  test('falls back to any voice explicitly named male when no curated match exists', () async {
    mockVoices = const [
      {'name': 'French Female', 'locale': 'fr-FR'},
      {'name': 'French Male', 'locale': 'fr-FR'},
    ];
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('Bonjour', languageCode: 'fr-FR');

    final setVoiceCall = calls.firstWhere((c) => c.method == 'setVoice');
    expect((setVoiceCall.arguments as Map)['name'], 'French Male');
  });

  test('never picks a voice whose name hints female when a non-female option exists', () async {
    mockVoices = const [
      {'name': 'Joanna', 'locale': 'ur-PK'},
      {'name': 'SomeUnknownVoice', 'locale': 'ur-PK'},
    ];
    final dataSource = TranslationSpeechDataSource(tts: FlutterTts());

    await dataSource.speak('Hello', languageCode: 'ur-PK');

    final setVoiceCall = calls.firstWhere((c) => c.method == 'setVoice');
    expect((setVoiceCall.arguments as Map)['name'], 'SomeUnknownVoice');
  });
}
