import '../entities/azkar_item.dart';
import '../repositories/islamic_tools_repository.dart';

class GetAzkar {
  final IslamicToolsRepository repository;

  const GetAzkar(this.repository);

  List<AzkarItem> call(AzkarCategory category) => repository.getAzkar(category);
}
