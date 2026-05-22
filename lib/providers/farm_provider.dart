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
  double waterFlow = 0;

  double humidity = 50;
  double wind = 2;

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
    double? newFlow,
    double? newHumidity,
    double? newWind,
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

    // Bolt: Use explicit equality checks to prevent redundant notifyListeners() calls
    // تحديث الحساسات
    if (newMoisture != null) {
      if (newMoisture != moisture) {
        moisture = newMoisture;
        changed = true;
      }
      // Bolt: Create new list reference to ensure Selector detects change
      // Always update history to maintain temporal regularity of samples
      moistureHistory = List.from(moistureHistory)..add(newMoisture);
      if (moistureHistory.length > 50) {
        moistureHistory.removeAt(0);
      }
      changed = true;
    }
    if (newTemp != null && newTemp != temp) {
      temp = newTemp;
      changed = true;
    }
    if (newSalinity != null && newSalinity != salinity) {
      salinity = newSalinity;
      changed = true;
    }
    if (newFlow != null && newFlow != waterFlow) {
      waterFlow = newFlow;
      changed = true;
    }
    if (newHumidity != null && newHumidity != humidity) {
      humidity = newHumidity;
      changed = true;
    }
    if (newWind != null && newWind != wind) {
      wind = newWind;
      changed = true;
    }

    // تحديث القرار
    if (decisionSource != "orchestrator" || source == "orchestrator") {
      if (irrigation != null && irrigation != irrigationDecision) {
        irrigationDecision = irrigation;
        changed = true;
      }
      if (water != null && water != waterNeed) {
        waterNeed = water;
        changed = true;
      }
      if (pred != null && pred != prediction) {
        prediction = pred;
        changed = true;
      }
      if (aiPred != null && aiPred != aiPrediction) {
        aiPrediction = aiPred;
        changed = true;
      }
      if (next != null && next != nextIrrigation) {
        nextIrrigation = next;
        changed = true;
      }
      if (fert != null && fert != fertilizer) {
        fertilizer = fert;
        changed = true;
      }
      if (weekly != null) {
        // Bolt: Collection comparison for weekly forecast
        bool listChanged = weekly.length != weeklyForecast.length;
        if (!listChanged) {
          for (int i = 0; i < weekly.length; i++) {
            if (weekly[i] != weeklyForecast[i]) {
              listChanged = true;
              break;
            }
          }
        }
        if (listChanged) {
          weeklyForecast = List.from(weekly);
          changed = true;
        }
      }
      if (hourly != null) {
        // Bolt: Collection comparison for hourly forecast
        bool listChanged = hourly.length != hourlyForecast.length;
        if (!listChanged) {
          for (int i = 0; i < hourly.length; i++) {
            if (hourly[i] != hourlyForecast[i]) {
              listChanged = true;
              break;
            }
          }
        }
        if (listChanged) {
          hourlyForecast = List.from(hourly);
          changed = true;
        }
      }
      if (source != decisionSource) {
        decisionSource = source;
        changed = true;
      }

      if (irrigation != null) {
        // Bolt: Create new list reference to ensure Selector detects change
        // Always update history to maintain temporal regularity of samples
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
        changed = true;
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
    double? newFlow,
    double? newHumidity,
    double? newWind,
  }) {
    updateBulk(
      newMoisture: newMoisture,
      newTemp: newTemp,
      newSalinity: newSalinity,
      newFlow: newFlow,
      newHumidity: newHumidity,
      newWind: newWind,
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