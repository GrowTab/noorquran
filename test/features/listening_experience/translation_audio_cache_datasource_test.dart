import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/listening_experience/data/datasources/translation_audio_cache_datasource.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _MockDio extends Mock implements Dio {}

class _FakePathProviderPlatform extends PathProviderPlatform {
  final String path;
  _FakePathProviderPlatform(this.path);

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  late Directory tempDir;
  late _MockDio dio;
  late TranslationAudioCacheDataSource dataSource;

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('translation_audio_cache_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    dio = _MockDio();
    dataSource = TranslationAudioCacheDataSource(dio);
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('cache miss returns the remote CDN URL immediately and downloads in the background', () async {
    when(() => dio.download(any(), any())).thenAnswer((invocation) async {
      final savePath = invocation.positionalArguments[1] as String;
      await File(savePath).writeAsBytes([1, 2, 3]);
      return Response(requestOptions: RequestOptions(path: ''), statusCode: 200);
    });

    final uri = await dataSource.resolvePlayableUri('en.walk', 1, 192);

    expect(uri, 'https://cdn.islamic.network/quran/audio/192/en.walk/1.mp3');

    // Background download runs after the microtask queue drains.
    await Future.delayed(const Duration(milliseconds: 50));
    final cachedFile = File('${tempDir.path}/translation_audio/en.walk/1.mp3');
    expect(cachedFile.existsSync(), isTrue);
    verify(() => dio.download(any(), any())).called(1);
  });

  test('cache hit returns the local path without touching the network', () async {
    final cachedFile = File('${tempDir.path}/translation_audio/en.walk/1.mp3');
    await cachedFile.create(recursive: true);
    await cachedFile.writeAsBytes([9, 9, 9]);

    final uri = await dataSource.resolvePlayableUri('en.walk', 1, 192);

    expect(uri, cachedFile.path);
    verifyNever(() => dio.download(any(), any()));
  });

  test('a failed download leaves no partial or corrupt file behind', () async {
    when(() => dio.download(any(), any())).thenThrow(Exception('network error'));

    await dataSource.resolvePlayableUri('en.walk', 1, 192);
    await Future.delayed(const Duration(milliseconds: 50));

    final cachedFile = File('${tempDir.path}/translation_audio/en.walk/1.mp3');
    final partialFile = File('${tempDir.path}/translation_audio/en.walk/1.mp3.part');
    expect(cachedFile.existsSync(), isFalse);
    expect(partialFile.existsSync(), isFalse);
  });

  test('never downloads the same verse twice', () async {
    when(() => dio.download(any(), any())).thenAnswer((invocation) async {
      final savePath = invocation.positionalArguments[1] as String;
      await File(savePath).writeAsBytes([1, 2, 3]);
      return Response(requestOptions: RequestOptions(path: ''), statusCode: 200);
    });

    await dataSource.resolvePlayableUri('en.walk', 1, 192);
    await Future.delayed(const Duration(milliseconds: 50));
    await dataSource.resolvePlayableUri('en.walk', 1, 192);
    await Future.delayed(const Duration(milliseconds: 50));

    verify(() => dio.download(any(), any())).called(1);
  });
}
