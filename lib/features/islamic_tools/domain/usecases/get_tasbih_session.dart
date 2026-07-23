import '../entities/tasbih_session.dart';
import '../repositories/islamic_tools_repository.dart';

class GetTasbihSession {
  final IslamicToolsRepository repository;

  const GetTasbihSession(this.repository);

  TasbihSession call() => repository.getTasbihSession();
}
