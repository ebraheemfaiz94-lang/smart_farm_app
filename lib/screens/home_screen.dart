import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../services/weather_service.dart';
import '../services/sensor_service.dart';
import '../services/farm_orchestrator.dart';
import '../providers/farm_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final dbRef = FirebaseDatabase.instance.ref("farm");

  // Bolt: Migrated waterFlow to FarmProvider to eliminate local setState triggers
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadWeather();
    listenToFirebase();
    fetchFromAPI();

    Future.delayed(Duration(seconds: 2), () {
      FarmOrchestrator.run(context);
    });

    timer = Timer.periodic(Duration(seconds: 8), (t) {
      fetchFromAPI();
      FarmOrchestrator.run(context);
    });
  }

  void loadWeather() async {
    try {
      final weather = await WeatherService.getWeatherData();

      final farm = Provider.of<FarmProvider>(context, listen: false);

      farm.updateSensors(
        newMoisture: farm.moisture,
        newTemp: (weather["temp"] ?? 0).toDouble(),
        newSalinity: farm.salinity,
      );

    } catch (e) {
      print("Weather error: $e");
    }
  }

  void listenToFirebase() {
    dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;

      if (data != null) {
        final farm = Provider.of<FarmProvider>(context, listen: false);

        farm.updateSensors(
          newMoisture: (data['humidity'] ?? 0).toDouble(),
          newTemp: (data['temp'] ?? 0).toDouble(),
          newSalinity: (data['soil'] ?? 0).toDouble(),
        );
      }
    });
  }

  void fetchFromAPI() async {
    try {
      final data = await SensorService.getSensors();

      final farm = Provider.of<FarmProvider>(context, listen: false);

      // Bolt: Centralized state update for all sensor data including waterFlow
      farm.updateSensors(
        newMoisture: (data['moisture'] ?? 0).toDouble(),
        newTemp: (data['temp'] ?? 0).toDouble(),
        newSalinity: (data['salinity'] ?? 0).toDouble(),
        newWaterFlow: (data['flow'] ?? 0).toDouble(),
      );

    } catch (e) {
      print("⚠️ API Error: $e");
    }
  }

  String getStatusFromData(_StatusData data) {
    if (data.moisture < 25) return "جفاف خطير";
    if (data.moisture < 40) return "تحتاج ري";
    if (data.salinity > 3) return "ملوحة خطيرة";
    if (data.salinity > 2) return "ملوحة مرتفعة";
    return "ممتازة";
  }

  IconData getStatusIconFromData(_StatusData data) {
    if (data.moisture < 25 || data.salinity > 3) return Icons.report_problem;
    if (data.moisture < 40 || data.salinity > 2) return Icons.warning;
    return Icons.check_circle;
  }

  Color getStatusColorFromData(_StatusData data) {
    if (data.moisture < 25) return Colors.red;
    if (data.moisture < 40) return Colors.orange;
    if (data.salinity > 2) return Colors.purple;
    return Colors.green;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Bolt: Optimized with targeted rebuilds using Selector
    return Scaffold(
      appBar: AppBar(title: Text("🚀 Smart Farm Dashboard")),
      drawer: const MainDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Selector<FarmProvider, _StatusData>(
              selector: (_, farm) => _StatusData(moisture: farm.moisture, salinity: farm.salinity),
              builder: (context, data, _) {
                final status = getStatusFromData(data);
                return Semantics(
                  label: "حالة المزرعة الحالية: $status",
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: getStatusColorFromData(data),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(getStatusIconFromData(data), color: Colors.white),
                        SizedBox(width: 10),
                        Text("حالة المزرعة",
                            style: TextStyle(color: Colors.white, fontSize: 18)),
                        Spacer(),
                        Text(status,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 20),

            sectionTitle("🌱 معلومات المزرعة"),
            Selector<FarmProvider, _FarmInfo>(
              selector: (_, farm) => _FarmInfo(
                crop: farm.crop,
                stage: farm.stage,
                area: farm.area,
                irrigationType: farm.irrigationType,
              ),
              builder: (context, info, _) => infoCardFromData(info),
            ),

            SizedBox(height: 20),

            sectionTitle("🧠 قرارات النظام"),
            Selector<FarmProvider, _DecisionData>(
              selector: (_, farm) => _DecisionData(
                irrigationDecision: farm.irrigationDecision,
                decisionSource: farm.decisionSource,
                waterNeed: farm.waterNeed,
                prediction: farm.prediction,
                nextIrrigation: farm.nextIrrigation,
                aiPrediction: farm.aiPrediction,
                fertilizer: farm.fertilizer,
              ),
              builder: (context, decision, _) => decisionCardFromData(decision),
            ),

            SizedBox(height: 20),

            sectionTitle("📊 بيانات الحساسات"),
            Selector<FarmProvider, _SensorData>(
              selector: (_, farm) => _SensorData(
                moisture: farm.moisture,
                salinity: farm.salinity,
                temp: farm.temp,
                waterFlow: farm.waterFlow,
              ),
              builder: (context, sensors, _) => sensorsGridFromData(sensors),
            ),

            SizedBox(height: 20),

            sectionTitle("📈 تطور الرطوبة"),
            Selector<FarmProvider, List<double>>(
              selector: (_, farm) => farm.moistureHistory,
              builder: (context, history, _) => chart(history),
            ),

            SizedBox(height: 20),

            sectionTitle("🔮 توقع الأسبوع"),
            Selector<FarmProvider, List<double>>(
              selector: (_, farm) => farm.weeklyForecast,
              builder: (context, forecast, _) => chart(forecast),
            ),

            // 🔥 الإضافة الجديدة فقط
            SizedBox(height: 20),
            sectionTitle("⏳ التوقع اللحظي"),
            Selector<FarmProvider, List<double>>(
              selector: (_, farm) => farm.moistureHistory,
              builder: (context, history, _) => futurePredictionFromHistory(history),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================
  // 🔮 التوقع اللحظي (Bolt: Optimized logic)
  // ==============================
  Widget futurePredictionFromHistory(List<double> history) {
    if (history.isEmpty) {
      return Text("لا توجد بيانات");
    }

    // Bolt: Calculate future values once per rebuild
    final double lastMoisture = history.last;
    final List<double> future = List.generate(6, (i) {
      int step = i + 1;
      double drop = step * (3.0 + step * 0.5) / 2;
      return (lastMoisture - drop).clamp(0, 100);
    });

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(future.length, (i) {
              return Column(
                children: [
                  Text("${i + 1}h"),
                  SizedBox(height: 5),
                  Text(
                    future[i].toStringAsFixed(0),
                    style: TextStyle(
                      color: future[i] < 30 ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            }),
          ),
          SizedBox(height: 10),
          Text(
            future.last < 30 ? "⚠️ جفاف قريب" : "✅ الوضع مستقر",
            style: TextStyle(fontWeight: FontWeight.bold),
          )
        ],
      ),
    );
  }

  // ==============================
  // باقي الكود (بدون تغيير)
  // ==============================

  Widget sectionTitle(String text) {
    return Text(text,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget infoCardFromData(_FarmInfo info) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("المحصول: ${info.crop}"),
          Text("المرحلة: ${info.stage}"),
          Text("المساحة: ${info.area} م²"),
          Text("نوع الري: ${info.irrigationType}"),
        ],
      ),
    );
  }

  Widget decisionCardFromData(_DecisionData decision) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("🚿 القرار: ${decision.irrigationDecision}", style: TextStyle(color: Colors.white)),
          Text("📡 المصدر: ${decision.decisionSource}", style: TextStyle(color: Colors.white70)),
          Text("💧 الاحتياج: ${decision.waterNeed.toStringAsFixed(2)} لتر", style: TextStyle(color: Colors.white)),
          Text("🔮 التوقع: ${decision.prediction}", style: TextStyle(color: Colors.white)),
          Text("⏱️ القادم: ${decision.nextIrrigation}", style: TextStyle(color: Colors.white)),
          Text("🤖 AI: ${decision.aiPrediction}", style: TextStyle(color: Colors.white)),
          Text("🌿 السماد: ${decision.fertilizer}", style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget sensorsGridFromData(_SensorData sensors) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: [
        sensorCard("رطوبة التربة", "${sensors.moisture.toStringAsFixed(1)}%", Icons.water_drop, "نسبة المياه المتوفرة في التربة حالياً"),
        sensorCard("الملوحة", sensors.salinity.toStringAsFixed(2), Icons.science, "مستوى تركيز الأملاح في التربة (EC)"),
        sensorCard("الحرارة", "${sensors.temp.toStringAsFixed(1)}°C", Icons.thermostat, "درجة حرارة البيئة المحيطة بالمحصول"),
        sensorCard("تدفق الماء", "${sensors.waterFlow.toStringAsFixed(1)} L/m", Icons.speed, "معدل تدفق المياه في نظام الري"),
      ],
    );
  }

  Widget chart(List<double> data) {
    return Container(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 100,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                data.length,
                (i) => FlSpot(i.toDouble(), data[i]),
              ),
              isCurved: true,
            )
          ],
        ),
      ),
    );
  }

  Widget sensorCard(String title, String value, IconData icon, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        label: "$title: $value",
        hint: tooltip,
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 4,
          margin: EdgeInsets.all(8),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Colors.green),
                SizedBox(height: 10),
                Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text(value, style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Bolt: Optimization helpers for Selector

class _StatusData {
  final double moisture;
  final double salinity;
  _StatusData({required this.moisture, required this.salinity});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _StatusData && runtimeType == other.runtimeType && moisture == other.moisture && salinity == other.salinity;

  @override
  int get hashCode => moisture.hashCode ^ salinity.hashCode;
}

class _FarmInfo {
  final String crop;
  final String stage;
  final double area;
  final String irrigationType;
  _FarmInfo({required this.crop, required this.stage, required this.area, required this.irrigationType});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _FarmInfo &&
          runtimeType == other.runtimeType &&
          crop == other.crop &&
          stage == other.stage &&
          area == other.area &&
          irrigationType == other.irrigationType;

  @override
  int get hashCode => crop.hashCode ^ stage.hashCode ^ area.hashCode ^ irrigationType.hashCode;
}

class _DecisionData {
  final String irrigationDecision;
  final String decisionSource;
  final double waterNeed;
  final String prediction;
  final String nextIrrigation;
  final String aiPrediction;
  final String fertilizer;

  _DecisionData({
    required this.irrigationDecision,
    required this.decisionSource,
    required this.waterNeed,
    required this.prediction,
    required this.nextIrrigation,
    required this.aiPrediction,
    required this.fertilizer,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _DecisionData &&
          runtimeType == other.runtimeType &&
          irrigationDecision == other.irrigationDecision &&
          decisionSource == other.decisionSource &&
          waterNeed == other.waterNeed &&
          prediction == other.prediction &&
          nextIrrigation == other.nextIrrigation &&
          aiPrediction == other.aiPrediction &&
          fertilizer == other.fertilizer;

  @override
  int get hashCode =>
      irrigationDecision.hashCode ^
      decisionSource.hashCode ^
      waterNeed.hashCode ^
      prediction.hashCode ^
      nextIrrigation.hashCode ^
      aiPrediction.hashCode ^
      fertilizer.hashCode;
}

class _SensorData {
  final double moisture;
  final double salinity;
  final double temp;
  final double waterFlow;

  _SensorData({required this.moisture, required this.salinity, required this.temp, required this.waterFlow});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _SensorData &&
          runtimeType == other.runtimeType &&
          moisture == other.moisture &&
          salinity == other.salinity &&
          temp == other.temp &&
          waterFlow == other.waterFlow;

  @override
  int get hashCode => moisture.hashCode ^ salinity.hashCode ^ temp.hashCode ^ waterFlow.hashCode;
}