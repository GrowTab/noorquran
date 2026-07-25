import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/custom_wird_item.dart';
import '../repositories/islamic_tools_repository.dart';

class SaveCustomWirdItems {
  final IslamicToolsRepository repository;

  const SaveCustomWirdItems(this.repository);

  Future<Either<Failure, Unit>> call(List<CustomWirdItem> items) => repository.saveCustomWirdItems(items);
}
