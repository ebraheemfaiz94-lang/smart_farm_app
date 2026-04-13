import 'hybrid_ai_service.dart';
import 'future_prediction_service.dart';

class SmartControllerService {

  static Future<Map<String, dynamic>> runSystem({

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
    // 🧠 1. القرار الأساسي (Hybrid AI)
    // =========================
    final aiResult = await HybridAIService.makeDecision(
      crop: crop,
      stage: stage,
      moisture: moisture,
      temp: temp,
      humidity: humidity,
      wind: wind,
      area: area,
      irrigationType: irrigationType,
      soilType: soilType,
      history: history,
    );

    String decision = aiResult["decision"];
    double water = aiResult["water"];
    double predicted = aiResult["predicted"];

    // =========================
    // 🔮 2. التوقع المستقبلي
    // =========================
    final future = FuturePredictionService.simulateFuture(
      currentMoisture: moisture,
      temp: temp,
      water: water,
      hours: 12, // 🔥 12 ساعة قدام
    );

    // =========================
    // 📊 3. تحليل الحالة العامة
    // =========================
    String status;

    if (moisture < 25) {
      status = "🚨 خطر (جفاف شديد)";
    } else if (moisture < 40) {
      status = "⚠️ يحتاج ري";
    } else if (moisture < 70) {
      status = "✅ جيد";
    } else {
      status = "💧 رطوبة عالية";
    }

    // =========================
    // ⏱️ 4. توقع الري القادم
    // =========================
    String nextIrrigation;

    if (predicted < 30) {
      nextIrrigation = "الآن";
    } else if (predicted < 40) {
      nextIrrigation = "بعد ساعة";
    } else if (predicted < 60) {
      nextIrrigation = "بعد 3 ساعات";
    } else {
      nextIrrigation = "لاحقاً";
    }

    // =========================
    // 🔥 الناتج النهائي
    // =========================
    return {
      "decision": decision,
      "water": water,
      "predicted": predicted,
      "status": status,
      "next": nextIrrigation,
      "future": future,
    };
  }
}