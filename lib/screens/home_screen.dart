import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';

import '../widgets/main_drawer.dart';
import '../services/weather_service.dart';
import '../services/sensor_service.dart';
import '../services/farm_orchestrator.dart';
import '../services/ai_engine.dart'; // 🔥 إضافة
import '../providers/farm_provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final dbRef = FirebaseDatabase.instance.ref("farm");

  double waterFlow = 0;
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
        newTemp: weather["temp"] ?? 0,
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

      farm.updateSensors(
        newMoisture: (data['moisture'] ?? 0).toDouble(),
        newTemp: (data['temp'] ?? 0).toDouble(),
        newSalinity: (data['salinity'] ?? 0).toDouble(),
      );

      setState(() {
        waterFlow = (data['flow'] ?? 0).toDouble();
      });

    } catch (e) {
      print("⚠️ API Error: $e");
    }
  }

  String getStatus(FarmProvider farm) {
    if (farm.moisture < 25) return "جفاف خطير";
    if (farm.moisture < 40) return "تحتاج ري";
    if (farm.salinity > 3) return "ملوحة خطيرة";
    if (farm.salinity > 2) return "ملوحة مرتفعة";
    return "ممتازة";
  }

  IconData getStatusIcon(FarmProvider farm) {
    if (farm.moisture < 25 || farm.salinity > 3) return Icons.report_problem;
    if (farm.moisture < 40 || farm.salinity > 2) return Icons.warning;
    return Icons.check_circle;
  }

  Color getStatusColor(FarmProvider farm) {
    if (farm.moisture < 25) return Colors.red;
    if (farm.moisture < 40) return Colors.orange;
    if (farm.salinity > 2) return Colors.purple;
    return Colors.green;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final farm = Provider.of<FarmProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("🚀 Smart Farm Dashboard")),
      drawer: MainDrawer(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Semantics(
              label: "حالة المزرعة الحالية: ${getStatus(farm)}",
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: getStatusColor(farm),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(getStatusIcon(farm), color: Colors.white),
                    SizedBox(width: 10),
                    Text("حالة المزرعة",
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                    Spacer(),
                    Text(getStatus(farm),
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            sectionTitle("🌱 معلومات المزرعة"),
            infoCard(farm),

            SizedBox(height: 20),

            sectionTitle("🧠 قرارات النظام"),
            decisionCard(farm),

            SizedBox(height: 20),

            sectionTitle("📊 بيانات الحساسات"),
            sensorsGrid(farm),

            SizedBox(height: 20),

            sectionTitle("📈 تطور الرطوبة"),
            chart(farm.moistureHistory),

            SizedBox(height: 20),

            sectionTitle("🔮 توقع الأسبوع"),
            chart(farm.weeklyForecast),

            // 🔥 الإضافة الجديدة فقط
            SizedBox(height: 20),
            sectionTitle("⏳ التوقع اللحظي"),
            futurePrediction(farm),
          ],
        ),
      ),
    );
  }

  // ==============================
  // 🔮 التوقع اللحظي
  // ==============================
  Widget futurePrediction(FarmProvider farm) {

    if (farm.moistureHistory.isEmpty) {
      return Text("لا توجد بيانات");
    }

    List<double> future = [];
    double current = farm.moistureHistory.last;

    for (int i = 1; i <= 6; i++) {
      current -= (1.5 + i * 0.5);
      current = current.clamp(0, 100);
      future.add(current);
    }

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
            future.last < 30
                ? "⚠️ جفاف قريب"
                : "✅ الوضع مستقر",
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

  Widget infoCard(FarmProvider farm) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("المحصول: ${farm.crop}"),
          Text("المرحلة: ${farm.stage}"),
          Text("المساحة: ${farm.area} م²"),
          Text("نوع الري: ${farm.irrigationType}"),
        ],
      ),
    );
  }

  Widget decisionCard(FarmProvider farm) {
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
          Text("🚿 القرار: ${farm.irrigationDecision}", style: TextStyle(color: Colors.white)),
          Text("📡 المصدر: ${farm.decisionSource}", style: TextStyle(color: Colors.white70)),
          Text("💧 الاحتياج: ${farm.waterNeed.toStringAsFixed(2)} لتر", style: TextStyle(color: Colors.white)),
          Text("🔮 التوقع: ${farm.prediction}", style: TextStyle(color: Colors.white)),
          Text("⏱️ القادم: ${farm.nextIrrigation}", style: TextStyle(color: Colors.white)),
          Text("🤖 AI: ${farm.aiPrediction}", style: TextStyle(color: Colors.white)),
          Text("🌿 السماد: ${farm.fertilizer}", style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget sensorsGrid(FarmProvider farm) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: [
        sensorCard("رطوبة التربة", "${farm.moisture.toStringAsFixed(1)}%", Icons.water_drop, "نسبة المياه المتوفرة في التربة حالياً"),
        sensorCard("الملوحة", farm.salinity.toStringAsFixed(2), Icons.science, "مستوى تركيز الأملاح في التربة (EC)"),
        sensorCard("الحرارة", "${farm.temp.toStringAsFixed(1)}°C", Icons.thermostat, "درجة حرارة البيئة المحيطة بالمحصول"),
        sensorCard("تدفق الماء", "${waterFlow.toStringAsFixed(1)} L/m", Icons.speed, "معدل تدفق المياه في نظام الري"),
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