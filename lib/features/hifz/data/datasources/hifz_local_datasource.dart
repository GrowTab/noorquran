import 'package:hive/hive.dart';

import '../models/memorization_plan_model.dart';
import '../models/memorized_ayah_model.dart';

abstract class HifzLocalDataSource {
  List<MemorizationPlanModel> getPlans();
  Future<void> savePlans(List<MemorizationPlanModel> plans);

  List<MemorizedAyahModel> getMemorizedAyahs();
  Future<void> saveMemorizedAyahs(List<MemorizedAyahModel> ayahs);
}

class HifzLocalDataSourceImpl implements HifzLocalDataSource {
  static const String _plansKey = 'plans';
  static const String _memorizedKey = 'memorized_ayahs';

  final Box hifzBox;

  const HifzLocalDataSourceImpl(this.hifzBox);

  @override
  List<MemorizationPlanModel> getPlans() {
    final raw = hifzBox.get(_plansKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw.map((e) => MemorizationPlanModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> savePlans(List<MemorizationPlanModel> plans) =>
      hifzBox.put(_plansKey, plans.map((p) => p.toJson()).toList());

  @override
  List<MemorizedAyahModel> getMemorizedAyahs() {
    final raw = hifzBox.get(_memorizedKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw.map((e) => MemorizedAyahModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> saveMemorizedAyahs(List<MemorizedAyahModel> ayahs) =>
      hifzBox.put(_memorizedKey, ayahs.map((a) => a.toJson()).toList());
}
