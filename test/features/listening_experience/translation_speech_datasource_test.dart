import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:noor_quran/features/listening_experience/data/datasources/translation_speech_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_tts');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'awaitSpeakCompletion':
        case 'setLanguage':
        case 'speak':
          return 1;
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
}
