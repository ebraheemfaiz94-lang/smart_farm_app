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
  // 🔄 تحديث الحساسات
  // ==============================
  void updateSensors({
    required double newMoisture,
    required double newTemp,
    required double newSalinity,
    double? newHumidity,
    double? newWind,
  }) {
    moisture = newMoisture;
    temp = newTemp;
    salinity = newSalinity;

    if (newHumidity != null) humidity = newHumidity;
    if (newWind != null) wind = newWind;

    moistureHistory.add(newMoisture);
    if (moistureHistory.length > 50) {
      moistureHistory.removeAt(0);
    }

    notifyListeners();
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

    // 🔥🔥🔥 منع التضارب (أهم سطر في المشروع كله)
    if (decisionSource == "orchestrator" && source != "orchestrator") {
      return;
    }

    if (irrigation != null) irrigationDecision = irrigation;
    if (water != null) waterNeed = water;
    if (pred != null) prediction = pred;
    if (aiPred != null) aiPrediction = aiPred;
    if (next != null) nextIrrigation = next;
    if (fert != null) fertilizer = fert;
    if (weekly != null) weeklyForecast = weekly;
    if (hourly != null) hourlyForecast = hourly;

    decisionSource = source;

    history.add({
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

    notifyListeners();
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