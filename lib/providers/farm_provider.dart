import 'package:flutter/material.dart';

class FarmProvider extends ChangeNotifier {

  // ==============================
  // 🌱 بيانات المحصول
  // ==============================
  String crop = "tomato";
  String stage = "نمو";
  double area = 1.0;
  String irrigationType = "drip";

  String soilType = "normal";

  // ==============================
  // 🌡 بيانات البيئة
  // ==============================
  double temp = 0;
  double moisture = 0;
  double salinity = 0;

  double humidity = 50;
  double wind = 2;

  // Bolt: Added waterFlow to centralize state and use Selector in UI
  double waterFlow = 0;

  // ==============================
  // 🤖 قرارات النظام
  // ==============================
  String irrigationDecision = "";
  double waterNeed = 0;
  String prediction = "";
  String aiPrediction = "";
  String nextIrrigation = "";

  String decisionSource = "system";

  // ==============================
  // 🌿 السماد
  // ==============================
  String fertilizer = "";

  // ==============================
  // 📈 بيانات التحليل
  // ==============================
  List<double> moistureHistory = [];
  List<double> weeklyForecast = [];
  List<double> hourlyForecast = [];

  // ==============================
  // 🧠 سجل كامل
  // ==============================
  List<Map<String, dynamic>> history = [];

  // ==============================
  // 🔄 تحديث بيانات المحصول
  // ==============================
  void updateCrop({
    required String newCrop,
    required String newStage,
    required double newArea,
    required String newIrrigation,
    String? newSoil,
  }) {
    if (crop == newCrop && stage == newStage && area == newArea && irrigationType == newIrrigation && (newSoil == null || soilType == newSoil)) {
      return;
    }

    crop = newCrop;
    stage = newStage;
    area = newArea;
    irrigationType = newIrrigation;

    if (newSoil != null) {
      soilType = newSoil;
    }

    notifyListeners();
  }

  // ==============================
  // ⚡ التحديث الموحد (Bolt Optimization)
  // يقلل من عدد مرات إعادة بناء الواجهة (Rebuilds)
  // ==============================
  void updateBulk({
    double? newMoisture,
    double? newTemp,
    double? newSalinity,
    double? newHumidity,
    double? newWind,
    double? newWaterFlow,
    String? irrigation,
    double? water,
    String? pred,
    String? aiPred,
    String? next,
    String? fert,
    List<double>? weekly,
    List<double>? hourly,
    String source = "system",
  }) {
    bool changed = false;

    // تحديث الحساسات مع التحقق من التغيير لتقليل Rebuilds
    if (newMoisture != null) {
      if (moisture != newMoisture) {
        moisture = newMoisture;
        // Bolt: Update history even if value is same to maintain temporal regularity in charts?
        // Actually, normally we want to record every sample.
        // But for UI notification, we only notify if something actually changed OR if it's a new sample point.
        moistureHistory = List.from(moistureHistory)..add(newMoisture);
        if (moistureHistory.length > 50) {
          moistureHistory.removeAt(0);
        }
        changed = true;
      } else {
        // Even if value is same, we might want to add to history for the chart to progress
        moistureHistory = List.from(moistureHistory)..add(newMoisture);
        if (moistureHistory.length > 50) {
          moistureHistory.removeAt(0);
        }
        changed = true;
      }
    }
    if (newTemp != null && temp != newTemp) {
      temp = newTemp;
      changed = true;
    }
    if (newSalinity != null && salinity != newSalinity) {
      salinity = newSalinity;
      changed = true;
    }
    if (newHumidity != null && humidity != newHumidity) {
      humidity = newHumidity;
      changed = true;
    }
    if (newWind != null && wind != newWind) {
      wind = newWind;
      changed = true;
    }
    if (newWaterFlow != null && waterFlow != newWaterFlow) {
      waterFlow = newWaterFlow;
      changed = true;
    }

    // تحديث القرار
    if (decisionSource != "orchestrator" || source == "orchestrator") {
      if (irrigation != null && irrigationDecision != irrigation) {
        irrigationDecision = irrigation;
        changed = true;
      }
      if (water != null && waterNeed != water) {
        waterNeed = water;
        changed = true;
      }
      if (pred != null && prediction != pred) {
        prediction = pred;
        changed = true;
      }
      if (aiPred != null && aiPrediction != aiPred) {
        aiPrediction = aiPred;
        changed = true;
      }
      if (next != null && nextIrrigation != next) {
        nextIrrigation = next;
        changed = true;
      }
      if (fert != null && fertilizer != fert) {
        fertilizer = fert;
        changed = true;
      }
      if (weekly != null) {
        weeklyForecast = weekly;
        changed = true;
      }
      if (hourly != null) {
        hourlyForecast = hourly;
        changed = true;
      }
      if (source != decisionSource) {
        decisionSource = source;
        changed = true;
      }

      if (changed && irrigation != null) {
        // Bolt: Create new list reference to ensure Selector detects change
        history = List.from(history)..add({
          "time": DateTime.now().toString(),
          "moisture": moisture,
          "temp": temp,
          "salinity": salinity,
          "decision": irrigationDecision,
          "water": waterNeed,
          "source": source,
        });

        if (history.length > 100) {
          history.removeAt(0);
        }
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  // ==============================
  // 🔄 تحديث الحساسات
  // ==============================
  void updateSensors({
    required double newMoisture,
    required double newTemp,
    required double newSalinity,
    double? newHumidity,
    double? newWind,
    double? newWaterFlow,
  }) {
    updateBulk(
      newMoisture: newMoisture,
      newTemp: newTemp,
      newSalinity: newSalinity,
      newHumidity: newHumidity,
      newWind: newWind,
      newWaterFlow: newWaterFlow,
    );
  }

  // ==============================
  // 🔥 تحديث القرار (🔥 تم التعديل هنا فقط)
  // ==============================
  void updateDecision({
    String? irrigation,
    double? water,
    String? pred,
    String? aiPred,
    String? next,
    String? fert,
    List<double>? weekly,
    List<double>? hourly,
    String source = "system",
  }) {
    updateBulk(
      irrigation: irrigation,
      water: water,
      pred: pred,
      aiPred: aiPred,
      next: next,
      fert: fert,
      weekly: weekly,
      hourly: hourly,
      source: source,
    );
  }

  // ==============================
  // 🔄 إعادة ضبط
  // ==============================
  void resetSystem() {
    irrigationDecision = "";
    waterNeed = 0;
    prediction = "";
    aiPrediction = "";
    nextIrrigation = "";
    fertilizer = "";
    weeklyForecast.clear();
    hourlyForecast.clear();

    notifyListeners();
  }
}