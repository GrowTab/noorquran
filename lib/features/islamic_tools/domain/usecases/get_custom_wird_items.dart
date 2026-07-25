import '../entities/custom_wird_item.dart';
import '../repositories/islamic_tools_repository.dart';

class GetCustomWirdItems {
  final IslamicToolsRepository repository;

  const GetCustomWirdItems(this.repository);

  List<CustomWirdItem> call() => repository.getCustomWirdItems();
}
