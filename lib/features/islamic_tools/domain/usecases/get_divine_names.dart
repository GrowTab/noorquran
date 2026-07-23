import '../entities/divine_name.dart';
import '../repositories/islamic_tools_repository.dart';

class GetDivineNames {
  final IslamicToolsRepository repository;

  const GetDivineNames(this.repository);

  List<DivineName> call() => repository.getDivineNames();
}
