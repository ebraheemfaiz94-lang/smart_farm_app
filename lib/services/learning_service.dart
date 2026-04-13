import 'database_service.dart';

class LearningService {

  // 💾 حفظ القرار
  static Future<void> saveDecision({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
    required String decision,
  }) async {
    await DatabaseService.insertDecision({
      "crop": crop,
      "stage": stage,
      "moisture": moisture,
      "temp": temp,
      "decision": decision,
    });
  }

  // 🤖 تحليل القرار الأفضل
  static Future<String> getBestDecision(String crop, String stage) async {
    var data = await DatabaseService.getDecisions(crop, stage);

    if (data.isEmpty) return "لا يوجد بيانات كافية";

    Map<String, int> count = {};

    for (var item in data) {
      String d = item["decision"];
      count[d] = (count[d] ?? 0) + 1;
    }

    String best = count.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return "🤖 القرار المتعلم: $best";
  }

  // =========================
  // 💧 WATER LEARNING
  // =========================

  static Future<double?> getLearnedWater(
    String crop,
    String stage,
    String soil,
    String weather,
  ) async {
    return await DatabaseService.getLearnedWater(
      crop,
      stage,
      soil,
      weather,
    );
  }

  static Future<void> updateLearning({
    required String crop,
    required String stage,
    required String soil,
    required String weather,
    required double waterUsed,
  }) async {
    await DatabaseService.updateLearning(
      crop: crop,
      stage: stage,
      soil: soil,
      weather: weather,
      waterUsed: waterUsed,
    );
  }

  // =========================
  // 🌿 FERTILIZER LEARNING (🔥 الجديد)
  // =========================

  static Future<Map<String, double>?> getLearnedFertilizer(
    String crop,
    String stage,
  ) async {
    return await DatabaseService.getLearnedFertilizer(
      crop,
      stage,
    );
  }

  static Future<void> updateFertilizer({
    required String crop,
    required String stage,
    required double n,
    required double p,
    required double k,
  }) async {
    await DatabaseService.updateFertilizer(
      crop: crop,
      stage: stage,
      n: n,
      p: p,
      k: k,
    );
  }
}