import '../repositories/tafsir_repository.dart';

class SetPreferredTafsirSource {
  final TafsirRepository repository;

  const SetPreferredTafsirSource(this.repository);

  Future<void> call(int resourceId) => repository.setPreferredTafsirSourceId(resourceId);
}
