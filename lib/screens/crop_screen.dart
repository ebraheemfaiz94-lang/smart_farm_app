// 🔥 نفس الاستيرادات + Hybrid AI
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../data/app_data.dart';
import '../services/learning_service.dart';
import '../services/weather_service.dart';
import '../services/ai_engine.dart';
import '../services/hybrid_ai_service.dart';
import '../services/data_collection_service.dart';
import '../services/crop_service.dart';
import '../providers/farm_provider.dart';

class CropScreen extends StatefulWidget {
  @override
  _CropScreenState createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {

  String selectedCrop = "tomato";
  String selectedStage = "نمو";
  double farmArea = 1.0;
  String irrigationType = "drip";
  String soilTypeUser = "normal";

  bool isConfigured = false;
  bool isProcessing = false;

  final controlRef = FirebaseDatabase.instance.ref("control");
  final sensorRef = FirebaseDatabase.instance.ref("farm");

  double totalWater = 0;
  double startWater = 0;
  bool isIrrigating = false;

  double? lastMoisture;

  List<double> moistureHistory = [];
  List<double> weekly = [];

  String irrigation = "";
  String prediction = "";
  String nextIrrigation = "";
  String aiPrediction = "";
  String trend = "";

  double waterNeed = 0;
  double weatherTemp = 0;

  @override
  void initState() {
    super.initState();
    listenToFirebase();
  }

  void listenToFirebase() {
    sensorRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return;

      double m = (data['humidity'] ?? 0).toDouble();

      if (lastMoisture != null && (lastMoisture! - m).abs() < 0.1) return;
      lastMoisture = m;

      AppData.moisture = m;
      AppData.temp = (data['temp'] ?? 0).toDouble();
      AppData.salinity = (data['soil'] ?? 0).toDouble();

      totalWater = (data['total_water'] ?? 0).toDouble();

      moistureHistory.add(m);
      if (moistureHistory.length > 50) {
        moistureHistory.removeAt(0);
      }

      // ❌ تم إيقاف القرار التلقائي هنا
      // calculateDecision();
    });
  }

  void calculateDecision() async {

    if (!isConfigured) return;

    setState(() {
      isProcessing = true;
    });

    double moisture = AppData.moisture;

    final weather = await WeatherService.getWeatherData();

    double temp = weather["temp"] ?? 0;
    double humidity = weather["humidity"] ?? 0;
    double wind = weather["wind"] ?? 0;

    String soilType = soilTypeUser;

    final result = await HybridAIService.makeDecision(
      crop: selectedCrop,
      stage: selectedStage,
      moisture: moisture,
      temp: temp,
      humidity: humidity,
      wind: wind,
      area: farmArea,
      irrigationType: irrigationType,
      soilType: soilType,
      history: moistureHistory,
    );

    String decision = result["decision"];
    double water = result["water"];
    double predicted = result["predicted"];
    String aiDecision = result["aiDecision"];

    weekly = AIEngine.weeklyForecast(moistureHistory);

    trend = (moistureHistory.length >= 2)
        ? (moistureHistory.last > moistureHistory[moistureHistory.length - 2]
            ? "📈 يتحسن"
            : "📉 يتدهور")
        : "—";

    prediction = predicted < 35 ? "⚠️ جفاف قادم" : "✅ مستقر";

    nextIrrigation = AIEngine.predictNextIrrigation(
      moisture: moisture,
      predicted: predicted,
    );

    aiPrediction = aiDecision;

    List<double> hourly = [];
    double current = moisture;

    for (int i = 1; i <= 6; i++) {
      current -= (1.5 + i * 0.5);
      current = current.clamp(0, 100);
      hourly.add(current);
    }

    double targetMoisture = 60;

    if (moisture < targetMoisture && !isIrrigating) {
      startWater = totalWater;
      isIrrigating = true;
      await controlRef.set({"pump": 1});
    }

    if (moisture >= targetMoisture && isIrrigating) {
      await controlRef.set({"pump": 0});
      isIrrigating = false;

      double usedWater = totalWater - startWater;

      await LearningService.updateLearning(
        crop: selectedCrop,
        stage: selectedStage,
        soil: soilType,
        weather: temp > 35 ? "hot" : "normal",
        waterUsed: usedWater,
      );
    }

    final farm = Provider.of<FarmProvider>(context, listen: false);

    farm.updateCrop(
      newCrop: selectedCrop,
      newStage: selectedStage,
      newArea: farmArea,
      newIrrigation: irrigationType,
      newSoil: soilTypeUser,
    );

    farm.updateSensors(
      newMoisture: moisture,
      newTemp: temp,
      newSalinity: AppData.salinity,
      newHumidity: humidity,
      newWind: wind,
    );

    farm.updateDecision(
      irrigation: decision,
      water: water,
      pred: prediction,
      aiPred: aiPrediction,
      next: nextIrrigation,
      fert: "",
      weekly: weekly,
      hourly: hourly,
      source: "hybrid_ai",
    );

    setState(() {
      irrigation = decision;
      waterNeed = water;
      weatherTemp = temp;
      isProcessing = false;
    });

    // إظهار رسالة نجاح بسيطة
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("تم تحديث قرارات النظام بنجاح"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    await DataCollectionService.saveData(
      crop: selectedCrop,
      stage: selectedStage,
      moisture: moisture,
      temp: temp,
      decision: decision,
    );
  }

  @override
  Widget build(BuildContext context) {
    final crops = CropService.getAllCrops();

    return Scaffold(
      appBar: AppBar(title: Text("🚀 Smart AI Farm")),
      drawer: const MainDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            DropdownButton<String>(
              value: selectedCrop,
              isExpanded: true,
              items: crops.map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (v) => setState(() => selectedCrop = v!),
            ),

            SizedBox(height: 10),

            DropdownButton<String>(
              value: selectedStage,
              isExpanded: true,
              items: AppData.stages.map((s) {
                return DropdownMenuItem(value: s, child: Text(s));
              }).toList(),
              onChanged: (v) => setState(() => selectedStage = v!),
            ),

            SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: "المساحة",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => farmArea = double.tryParse(v) ?? 1,
            ),

            SizedBox(height: 10),

            DropdownButton<String>(
              value: irrigationType,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: "drip", child: Text("تنقيط")),
                DropdownMenuItem(value: "sprinkler", child: Text("رش")),
              ],
              onChanged: (v) => setState(() => irrigationType = v!),
            ),

            SizedBox(height: 10),

            DropdownButton<String>(
              value: soilTypeUser,
              isExpanded: true,
              items: [
                DropdownMenuItem(value: "normal", child: Text("عادية")),
                DropdownMenuItem(value: "sandy", child: Text("رملية")),
                DropdownMenuItem(value: "clay", child: Text("طينية")),
              ],
              onChanged: (v) => setState(() => soilTypeUser = v!),
            ),

            SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing
                    ? null
                    : () {
                        isConfigured = true;
                        calculateDecision();
                      },
                child: isProcessing
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text("تشغيل النظام"),
              ),
            ),

            SizedBox(height: 20),

            Text("🧠 القرار: $irrigation"),
            Text("🌤 الطقس: ${weatherTemp.toStringAsFixed(1)}°C"),
            Text("💧 الاحتياج: ${waterNeed.toStringAsFixed(2)} لتر"),
            Text("🤖 AI: $aiPrediction"),
            Text("📈 الاتجاه: $trend"),

            SizedBox(height: 20),

            Container(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        moistureHistory.length,
                        (i) => FlSpot(i.toDouble(), moistureHistory[i]),
                      ),
                      isCurved: true,
                    )
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            Container(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        weekly.length,
                        (i) => FlSpot(i.toDouble(), weekly[i]),
                      ),
                      isCurved: true,
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}