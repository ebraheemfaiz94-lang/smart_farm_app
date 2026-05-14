import '../utils/smart_logic.dart';
import 'ai_engine.dart';
import 'learning_service.dart';

class HybridAIService {

  static Future<Map<String, dynamic>> makeDecision({
    required String crop,
    required String stage,
    required double moisture,
    required double temp,
    required double humidity,
    required double wind,
    required double area,
    required String irrigationType,
    required String soilType,
    required List<double> history,
  }) async {

    // =========================
    // 1️⃣ SmartLogic (أساس)
    // =========================
    final smart = SmartLogic.getSmartDecision(
      crop: crop,
      stage: stage,
      moisture: moisture,
      temp: temp,
      humidity: humidity,
      wind: wind,
      area: area,
      irrigationType: irrigationType,
      soilType: soilType,
    );

    String decision = smart["decision"];
    double water = smart["water"];

    // =========================
    // 2️⃣ AI Prediction
    // =========================
    double predicted = AIEngine.predictMoisture(history);

    String aiDecision = AIEngine.advancedDecision(
      moisture: moisture,
      predicted: predicted,
      temp: temp,
      history: history,
    );

    // =========================
    // 3️⃣ Learning (تصحيح)
    // =========================
    String weatherType = temp > 35 ? "hot" : "normal";

    double? learnedWater = await LearningService.getLearnedWater(
      crop,
      stage,
      soilType,
      weatherType,
    );

    // 🔥 تعديل الماء حسب التعلم
    if (learnedWater != null) {
      water = (water + learnedWater) / 2;
    }

    // =========================
    // 4️⃣ الدمج النهائي
    // =========================
    String finalDecision = decision;

    if (aiDecision.contains("🚨")) {
      finalDecision = aiDecision; // AI له أولوية بالخطر
    }

    return {
      "decision": finalDecision,
      "water": water,
      "predicted": predicted,
      "aiDecision": aiDecision,
    };
  }
}