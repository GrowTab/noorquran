import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/islamic_tools_repository.dart';

class ToggleFavoriteDivineName {
  final IslamicToolsRepository repository;

  const ToggleFavoriteDivineName(this.repository);

  Future<Either<Failure, Unit>> call(int number) => repository.toggleFavoriteDivineName(number);
}
