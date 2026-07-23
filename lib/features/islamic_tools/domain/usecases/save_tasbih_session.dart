import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/tasbih_session.dart';
import '../repositories/islamic_tools_repository.dart';

class SaveTasbihSession {
  final IslamicToolsRepository repository;

  const SaveTasbihSession(this.repository);

  Future<Either<Failure, Unit>> call(TasbihSession session) => repository.saveTasbihSession(session);
}
