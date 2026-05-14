import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/farm_provider.dart';
import 'weather_service.dart';
import 'hybrid_ai_service.dart';
import 'ai_engine.dart';

class FarmOrchestrator {

  static bool _isRunning = false; // 🔥 منع التكرار

  static Future<void> run(BuildContext context) async {

    if (_isRunning) return; // 🔥 يمنع التشغيل المتكرر
    _isRunning = true;

    final farm = Provider.of<FarmProvider>(context, listen: false);

    try {

      // =========================
      // 🛑 تحقق من جاهزية البيانات
      // =========================
      if (farm.crop.isEmpty || farm.stage.isEmpty) {
        _isRunning = false;
        return;
      }

      if (farm.moisture == 0) {
        _isRunning = false;
        return;
      }

      // =========================
      // 🌦 جلب الطقس
      // =========================
      final weather = await WeatherService.getWeatherData();

      double temp = weather["temp"] ?? farm.temp;
      double humidity = weather["humidity"] ?? farm.humidity;
      double wind = weather["wind"] ?? farm.wind;

      // =========================
      // 🧠 Hybrid AI القرار المركزي
      // =========================
      final result = await HybridAIService.makeDecision(
        crop: farm.crop,
        stage: farm.stage,
        moisture: farm.moisture,
        temp: temp,
        humidity: humidity,
        wind: wind,
        area: farm.area,
        irrigationType: farm.irrigationType,
        soilType: farm.soilType,
        history: farm.moistureHistory,
      );

      String decision = result["decision"];
      double water = result["water"];
      double predicted = result["predicted"];
      String aiDecision = result["aiDecision"];

      // =========================
      // 📊 التوقعات
      // =========================
      List<double> weekly = AIEngine.weeklyForecast(farm.moistureHistory);

      List<double> hourly = [];
      double current = farm.moisture;

      for (int i = 1; i <= 6; i++) {
        current -= (1.5 + i * 0.5);
        current = current.clamp(0, 100);
        hourly.add(current);
      }

      String prediction =
          predicted < 35 ? "⚠️ جفاف قادم" : "✅ مستقر";

      String next = AIEngine.predictNextIrrigation(
        moisture: farm.moisture,
        predicted: predicted,
      );

      // =========================
      // 🔥 تحديث النظام (بدون تكرار بيانات)
      // =========================
      farm.updateSensors(
        newMoisture: farm.moisture, // فقط تحديث الطقس
        newTemp: temp,
        newSalinity: farm.salinity,
        newHumidity: humidity,
        newWind: wind,
      );

      farm.updateDecision(
        irrigation: decision,
        water: water,
        pred: prediction,
        aiPred: aiDecision,
        next: next,
        weekly: weekly,
        hourly: hourly,
        source: "orchestrator", // 👑 القائد
      );

    } catch (e) {
      print("❌ Orchestrator Error: $e");
    }

    _isRunning = false;
  }
}