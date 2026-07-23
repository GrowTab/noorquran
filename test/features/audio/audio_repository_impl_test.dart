import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/audio/data/audio_repository_impl.dart';
import 'package:noor_quran/features/audio/domain/entities/reciter.dart';

void main() {
  test('getReciters returns the full static reciter list', () {
    const repository = AudioRepositoryImpl();

    expect(repository.getReciters(), kAvailableReciters);
    expect(repository.getReciters(), isNotEmpty);
  });
}
